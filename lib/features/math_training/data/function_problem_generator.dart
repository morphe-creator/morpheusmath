import 'dart:math';

import 'package:morpheusmath/features/math_training/data/high_geometry_explanation.dart';
import 'package:morpheusmath/features/math_training/data/linear_area_to_intercept_problems.dart';
import 'package:morpheusmath/features/math_training/data/linear_intercept_triangle_problems.dart';
import 'package:morpheusmath/features/math_training/data/linear_intersection_problems.dart';
import 'package:morpheusmath/features/math_training/data/linear_quad_area_problems.dart';
import 'package:morpheusmath/features/math_training/data/linear_two_line_tri_area_problems.dart';
import 'package:morpheusmath/features/math_training/data/quadratic_identify.dart';
import 'package:morpheusmath/features/math_training/data/quadratic_tail_problems.dart';
import 'package:morpheusmath/features/math_training/data/quadratic_triangle_area_problems.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_utils.dart';
import 'package:morpheusmath/features/math_training/domain/quadratic_problem_types.dart';

class FunctionProblemGenerator {
  static const _gridMax = kFunctionGridMax;
  static const _plotGridMax = kFunctionPlotGridMax;

  List<MathProblem> generate(String levelId, int count, {String? typeId}) {
    final selectedTypes = typeId
        ?.split(',')
        .map((id) => id.trim())
        .where((id) => id.isNotEmpty)
        .toSet();
    if (selectedTypes != null &&
        selectedTypes.isNotEmpty &&
        quadraticProblemTypesFor(levelId).length > 1) {
      // 한 유형만 골라도 원래 생성기의 다양한 숫자 조합을 충분히 만든 뒤
      // 문제 문장으로 분류한다. 전체 선택은 화면에서 typeId를 생략하므로
      // 기존 생성 순서와 문제 품질을 그대로 유지한다.
      final pool = generate(levelId, max(count * 5, 40));
      final filtered = pool
          .where(
            (problem) =>
                selectedTypes.contains(quadraticProblemTypeFor(levelId, problem)),
          )
          .toList();
      if (filtered.isNotEmpty) {
        return [
          for (var index = 0; index < count; index++)
            filtered[index % filtered.length],
        ];
      }
    }
    return switch (levelId) {
      'M-FN-01' => _generatePlaneRegions(count),
      'M-FN-02' => _generatePlotPoints(count),
      'M-FN-03' => _generateProportionalSlope(count, typeId: typeId),
      'M-FN-47' => _generateProportionGraphCompare(count, typeId: typeId),
      'M-FN-04' => _generateSlopeRanking(count, typeId: typeId),
      'M-FN-05' => _generateLinearIdentify(count, typeId: typeId),
      'M-FN-06' => _generateSlopeWithIntercept(count, typeId: typeId),
      'M-FN-07' => _generateInterceptsFromEquation(count, typeId: typeId),
      'M-FN-08' => _generateSingleInterceptFromGraph(count, typeId: typeId),
      'M-FN-09' => _generateLinearFromTwoPoints(count, typeId: typeId),
      'M-FN-10' => _generateSlopeFromIntercepts(count, typeId: typeId),
      'M-FN-11' => _generateLinearFromIntercepts(count, typeId: typeId),
      'M-FN-12' => _generateQuadraticIdentify(count),
      'M-FN-13' => _generateQuadraticACompare(count),
      'M-FN-14' => _generateQuadraticAFromPoint(count),
      'M-FN-15' => _generateQuadraticGraphChoice(count),
      'M-FN-16' => _generateQuadraticVerticalShift(count),
      'M-FN-17' => _generateQuadraticHorizontalShift(count),
      'M-FN-18' => _generateQuadraticVertexForm(count),
      'M-FN-19' => _generateQuadraticAxis(count),
      'M-FN-20' => _generateQuadraticVertexFromStandard(count),
      'M-FN-21' => _generateQuadraticInterceptEquation(count),
      'M-FN-22' => _generateQuadraticDiscriminantGraph(count),
      'M-FN-23' => _generateQuadraticMaxMin(count),
      'M-FN-24' => _generateQuadraticRestrictedDomain(count),
      'M-FN-25' => _generateQuadraticFromVertexPoint(count),
      'M-FN-26' => _generateQuadraticFromRootsPoint(count),
      'M-FN-27' => _generateQuadraticEquationFromGraph(count),
      'M-FN-28' => _generateQuadraticApplication(count),
      'M-FN-38' => QuadraticTriangleAreaProblems.generate(count),
      'M-FN-43' ||
      'M-FN-44' ||
      'M-FN-45' ||
      'M-FN-46' => QuadraticTailProblems.generate(levelId, count),
      'M-FN-29' => _generateCoordinateReading(count),
      'M-FN-30' => _generateChangeReading(count),
      'M-FN-31' => _generateVariationIdentify(count),
      'M-FN-32' => _generateInverseVariation(count),
      'M-FN-33' => _generateLinearModelEquation(count),
      'M-FN-34' => _generateLinearModelValue(count),
      'M-FN-35' => LinearIntersectionProblems.generate(count, typeId: typeId),
      'M-FN-36' => _generateLinearContextInterpret(count),
      'M-FN-37' => _generateLinearReview(count),
      'M-FN-39' => LinearQuadAreaProblems.generate(count, typeId: typeId),
      'M-FN-40' => LinearInterceptTriangleProblems.generate(
        count,
        typeId: typeId,
      ),
      'M-FN-41' => LinearAreaToInterceptProblems.generate(
        count,
        typeId: typeId,
      ),
      'M-FN-42' => LinearTwoLineTriAreaProblems.generate(count, typeId: typeId),
      _ => const [],
    };
  }

  /// 개발용 헬퍼: 각 레벨의 대략적인 고유 문제 생성 가능 수를 반환
  /// (실제 생성 시 중복 제거 후 대략치)
  int getApproximateUniqueProblemCount(String levelId) {
    // 실제로는 generate를 여러 번 호출해서 seen set 크기를 세는 게 정확하지만,
    // 성능을 위해 하드코딩된 대략치 + 로직 기반 추정
    return switch (levelId) {
      'M-FN-01' => 40, // 영역 선택 + 점→구역 객관식
      'M-FN-02' => 40, // 점 찍기 + 순서·축 객관식
      'M-FN-29' || 'M-FN-30' => 80, // 우리가 확장한 것
      'M-FN-33' || 'M-FN-34' => 70, // 우리가 확장한 것
      'M-FN-35' => 65, // 우리가 확장한 것
      'M-FN-36' => 90, // 우리가 확장한 것
      'M-FN-03' || 'M-FN-31' => 80,
      'M-FN-04' => 80, // 그래프 조합이 문항을 가름
      'M-FN-12' || 'M-FN-13' || 'M-FN-14' || 'M-FN-15' => 80,
      'M-FN-16' || 'M-FN-17' => 60, // 평행이동
      'M-FN-18' || 'M-FN-19' || 'M-FN-20' || 'M-FN-21' => 50,
      'M-FN-22' || 'M-FN-23' || 'M-FN-24' => 55,
      'M-FN-25' || 'M-FN-26' || 'M-FN-27' => 50,
      'M-FN-28' => 70,
      'M-FN-38' => 80, // 절편·꼭짓점 삼각형 넓이
      'M-FN-45' || 'M-FN-46' => 80,
      _ => 30, // 기본값 (확장 전)
    };
  }

  /// M-FN-01: 사분면·축·원점. 좌표평면을 누르거나, 점의 구역을 고른다.
  List<MathProblem> _generatePlaneRegions(int count) {
    final rng = Random(levelIdSeed('M-FN-01'));
    final regions = List<PlaneRegion>.from(PlaneRegion.values)..shuffle(rng);
    var regionI = 0;
    var pointI = 0;
    var axisI = 0;
    final pointBank = _fn01PointRegionBank()..shuffle(rng);
    final axisBank = _fn01AxisOriginBank()..shuffle(rng);
    final conceptBank = _fn01ConceptBank()..shuffle(rng);
    final buckets = <List<MathProblem> Function()>[
      () {
        final p = _planeRegionProblem(regions[regionI % regions.length]);
        regionI++;
        return [p];
      },
      () {
        final p = pointBank[pointI % pointBank.length];
        pointI++;
        return [p];
      },
      () {
        final p = axisBank[axisI % axisBank.length];
        axisI++;
        return [p];
      },
      () => [conceptBank[rng.nextInt(conceptBank.length)]],
    ];
    final out = <MathProblem>[];
    final seen = <String>{};
    var i = 0;
    while (out.length < count && i < count * 30) {
      final made = buckets[i % buckets.length]();
      i++;
      for (final p in made) {
        if (seen.add(p.question)) out.add(p);
        if (out.length >= count) break;
      }
    }
    return out;
  }

  MathProblem _planeRegionProblem(PlaneRegion region) {
    final (left, right) = _fn01RegionExplain(region);
    return MathProblem(
      question: '좌표평면에서 ${region.labelKo}을 누르세요.',
      answer: region.answerCode,
      explanation: DualPaneText.encode(left, right),
      hint: '부호를 보고 사분면·축·원점을 고릅니다. 0이 있으면 축 또는 원점입니다.',
      functionExtras: FunctionProblemExtras(
        kind: FunctionQuizKind.planeRegion,
        region: region,
      ),
    );
  }

  (String, String) _fn01RegionExplain(PlaneRegion region) => switch (region) {
    PlaneRegion.q1 => (
      '【적용공식】\n제1사분면: x>0, y>0 (오른위)\n\n정답 제1사분면\n한 줄: 오른쪽이면서 위',
      '원점의 오른쪽이면서 위쪽인 칸입니다. 예) (3, 2). 축 위가 아니므로 사분면입니다. 반시계로 셀 때 맨 처음이 제1사분면입니다.',
    ),
    PlaneRegion.q2 => (
      '【적용공식】\n제2사분면: x<0, y>0 (왼위)\n\n정답 제2사분면\n한 줄: 왼쪽이면서 위',
      '원점의 왼쪽이면서 위쪽인 칸입니다. 예) (−3, 5). x가 음·y가 양이면 제2사분면입니다.',
    ),
    PlaneRegion.q3 => (
      '【적용공식】\n제3사분면: x<0, y<0 (왼아래)\n\n정답 제3사분면\n한 줄: 왼쪽이면서 아래',
      '원점의 왼쪽이면서 아래쪽인 칸입니다. 예) (−2, −3). x·y가 둘 다 음이면 제3사분면입니다.',
    ),
    PlaneRegion.q4 => (
      '【적용공식】\n제4사분면: x>0, y<0 (오른아래)\n\n정답 제4사분면\n한 줄: 오른쪽이면서 아래',
      '원점의 오른쪽이면서 아래쪽인 칸입니다. 예) (3, −2). x가 양·y가 음이면 제4사분면입니다.',
    ),
    PlaneRegion.xAxis => (
      '【적용공식】\nx축: y=0, x≠0\n축은 사분면이 아님\n\n정답 x축\n한 줄: 가로 직선 위는 사분면이 아님',
      'y좌표가 0이면 가로축 위에 있습니다. 예) (3, 0), (−2, 0). 축은 네 칸의 경계이므로 사분면이 아닙니다.',
    ),
    PlaneRegion.yAxis => (
      '【적용공식】\ny축: x=0, y≠0\n축은 사분면이 아님\n\n정답 y축\n한 줄: 세로 직선 위는 사분면이 아님',
      'x좌표가 0이면 세로축 위에 있습니다. 예) (0, 4), (0, −1). 축 위의 점은 사분면에 속하지 않습니다.',
    ),
    PlaneRegion.origin => (
      '【적용공식】\n원점: (0, 0)\n사분면이 아님\n\n정답 원점\n한 줄: 두 축이 만나는 점',
      'x=0이고 y=0인 점이 원점입니다. 원점은 사분면에 속하지 않습니다.',
    ),
  };

  List<MathProblem> _fn01PointRegionBank() {
    const items = <(int, int, String)>[
      (3, 2, '제1사분면'),
      (1, 4, '제1사분면'),
      (-4, 1, '제2사분면'),
      (-3, 5, '제2사분면'),
      (-2, -3, '제3사분면'),
      (-5, -1, '제3사분면'),
      (5, -1, '제4사분면'),
      (2, -4, '제4사분면'),
    ];
    return [
      for (final (x, y, ans) in items)
        _fn01Mc(
          question: '점 ($x, $y)는 어디에 있습니까?',
          answer: ans,
          options: const ['제1사분면', '제2사분면', '제3사분면', '제4사분면'],
          summary:
              '정답 $ans\n부호: x=${x < 0 ? '음' : '양'}, y=${y < 0 ? '음' : '양'}\n한 줄: 부호로 사분면을 정한다',
          explanation:
              'x=${x < 0 ? '음수' : '양수'}, y=${y < 0 ? '음수' : '양수'}이므로 $ans입니다. '
              '축 위(x=0 또는 y=0)가 아니므로 사분면에 속합니다. 번호는 반시계 1→2→3→4입니다.',
        ),
    ];
  }

  List<MathProblem> _fn01AxisOriginBank() {
    const items = <(int, int, String)>[
      (4, 0, 'x축'),
      (-2, 0, 'x축'),
      (0, 3, 'y축'),
      (0, -5, 'y축'),
      (0, 0, '원점'),
    ];
    return [
      for (final (x, y, ans) in items)
        _fn01Mc(
          question: '점 ($x, $y)는 어디에 있습니까?',
          answer: ans,
          options: const ['제1사분면', 'x축', 'y축', '원점'],
          summary: '정답 $ans\n($x, $y)\n한 줄: 0이 있으면 축 또는 원점',
          explanation: x == 0 && y == 0
              ? 'x=0, y=0이므로 원점입니다. 원점은 사분면에 속하지 않습니다.'
              : y == 0
              ? 'y=0이고 x≠0이므로 x축 위의 점입니다. 축은 사분면이 아닙니다.'
              : 'x=0이고 y≠0이므로 y축 위의 점입니다. 축은 사분면이 아닙니다.',
        ),
    ];
  }

  List<MathProblem> _fn01ConceptBank() => [
    _fn01Mc(
      question: '사분면의 번호는 어느 방향으로 붙입니까?',
      answer: '반시계 방향 (오른위부터 1→2→3→4)',
      options: const [
        '반시계 방향 (오른위부터 1→2→3→4)',
        '시계 방향 (오른위부터 1→4→3→2)',
        '위에서 아래로 1→2→3→4',
        '원점에서 멀어지는 순',
      ],
      summary: '정답 반시계 1→2→3→4\n시작: 제1사분면(오른위)\n한 줄: 시계 반대',
      explanation:
          '제1사분면은 오른위입니다. 거기서 왼쪽으로 돌아가며 2, 3, 4를 붙입니다. 시계 방향으로 세면 번호가 바뀝니다.',
    ),
    _fn01Mc(
      question: '다음 중 사분면에 속하는 점은?',
      answer: '(2, −1)',
      options: const ['(3, 0)', '(0, 2)', '(0, 0)', '(2, −1)'],
      summary: '정답 (2, −1)\n제4사분면\n한 줄: x=0 또는 y=0 이면 사분면 밖',
      explanation:
          '(3, 0)은 x축, (0, 2)는 y축, (0, 0)은 원점입니다. (2, −1)만 x≠0, y≠0이므로 제4사분면에 속합니다.',
    ),
    _fn01Mc(
      question: '원점에 대한 설명으로 옳은 것은?',
      answer: '두 축이 만나는 점 (0, 0)이고 사분면이 아니다',
      options: const [
        '두 축이 만나는 점 (0, 0)이고 사분면이 아니다',
        '제1사분면에 속한다',
        'x축만 지나는 점이다',
        '(1, 1)과 같은 점이다',
      ],
      summary: '정답 원점 = (0, 0)\n사분면 아님\n한 줄: 두 축의 만남',
      explanation: '원점은 x축과 y축이 만나는 (0, 0)입니다. 사분면은 축을 뺀 네 칸이므로 원점은 사분면이 아닙니다.',
    ),
  ];

  MathProblem _fn01Mc({
    required String question,
    required String answer,
    required List<String> options,
    required String summary,
    required String explanation,
  }) {
    return _quadraticMc(
      question: question,
      answer: options.indexOf(answer) + 1,
      options: options,
      summary: summary,
      explanation: explanation,
    );
  }

  /// M-FN-02: (x, y)를 원점→가로→세로 순으로 찍는다.
  List<MathProblem> _generatePlotPoints(int count) {
    final rng = Random(levelIdSeed('M-FN-02'));
    const curated = <(int, int)>[
      (3, -2),
      (-4, 2),
      (1, 4),
      (-2, -3),
      (4, 0),
      (0, -3),
      (0, 0),
      (2, -1),
    ];
    var curatedI = 0;
    var conceptI = 0;
    final conceptBank = _fn02ConceptBank()..shuffle(rng);
    final buckets = <List<MathProblem> Function()>[
      () {
        final (x, y) = curated[curatedI % curated.length];
        curatedI++;
        return [_fn02PlotProblem(x, y)];
      },
      () {
        final x = rng.nextInt(_plotGridMax * 2 + 1) - _plotGridMax;
        final y = rng.nextInt(_plotGridMax * 2 + 1) - _plotGridMax;
        return [_fn02PlotProblem(x, y)];
      },
      () {
        final p = conceptBank[conceptI % conceptBank.length];
        conceptI++;
        return [p];
      },
    ];
    final out = <MathProblem>[];
    final seen = <String>{};
    var i = 0;
    while (out.length < count && i < count * 40) {
      final made = buckets[i % buckets.length]();
      i++;
      for (final p in made) {
        if (seen.add(p.question)) out.add(p);
        if (out.length >= count) break;
      }
    }
    return out;
  }

  MathProblem _fn02PlotProblem(int x, int y) {
    final point = GridPoint(x, y);
    final (left, right) = _fn02PlotExplain(x, y);
    return MathProblem(
      question: '점 ($x, $y)을 좌표평면에 찍으세요.',
      answer: point.answerCode,
      explanation: DualPaneText.encode(left, right),
      hint: '원점에서 가로(x) 먼저, 그다음 세로(y)입니다.',
      functionExtras: FunctionProblemExtras(
        kind: FunctionQuizKind.plotPoint,
        targetPoint: point,
      ),
    );
  }

  (String, String) _fn02PlotExplain(int x, int y) {
    final xMove = x > 0
        ? '오른쪽 ${x}칸'
        : x < 0
        ? '왼쪽 ${x.abs()}칸'
        : '가로는 그대로';
    final yMove = y > 0
        ? '위 ${y}칸'
        : y < 0
        ? '아래 ${y.abs()}칸'
        : '세로는 그대로';
    final zone = _fn02Zone(x, y);
    final left =
        '【적용공식】\n원점 → x($xMove) → y($yMove)\n\n정답 ($x, $y)\n한 줄: 가로 먼저, 세로 나중';
    final right = (x == 0 && y == 0)
        ? '원점 (0, 0)은 이미 출발점입니다. 이동하지 않습니다. 원점은 사분면이 아닙니다.'
        : '원점에서 $xMove, 이어서 $yMove 가면 ($x, $y)입니다. 이 점은 $zone입니다. (x, y)와 (y, x)는 다른 점일 수 있습니다.';
    return (left, right);
  }

  String _fn02Zone(int x, int y) {
    if (x == 0 && y == 0) return '원점';
    if (y == 0) return 'x축';
    if (x == 0) return 'y축';
    if (x > 0 && y > 0) return '제1사분면';
    if (x < 0 && y > 0) return '제2사분면';
    if (x < 0 && y < 0) return '제3사분면';
    return '제4사분면';
  }

  List<MathProblem> _fn02ConceptBank() => [
    _quadraticMc(
      question: '점 (3, −2)를 찍는 순서로 옳은 것은?',
      answer: 1,
      options: const [
        '원점 → 오른쪽 3칸 → 아래 2칸',
        '원점 → 아래 2칸 → 오른쪽 3칸',
        '원점 → 왼쪽 3칸 → 위 2칸',
        '(2, 3) 자리에 찍는다',
      ],
      summary: '【적용공식】\n원점 → x(가로) → y(세로)\n\n정답 오른쪽 3, 아래 2\n한 줄: 가로 먼저',
      explanation:
          '첫 수 3은 가로이므로 먼저 오른쪽 3칸입니다. 둘째 수 −2는 세로이므로 그다음 아래 2칸입니다. 세로부터 가면 (3, −2)가 아닙니다.',
    ),
    _quadraticMc(
      question: '(2, 3)과 (3, 2)에 대한 설명으로 옳은 것은?',
      answer: 1,
      options: const ['서로 다른 점이다', '같은 점이다', '둘 다 원점이다', '둘 다 y축 위의 점이다'],
      summary: '【적용공식】\n(x, y) ≠ (y, x)\n\n정답 서로 다른 점\n한 줄: 순서가 바뀌면 다른 자리',
      explanation:
          '(2, 3)은 오른쪽 2·위 3이고, (3, 2)는 오른쪽 3·위 2입니다. 가로와 세로가 바뀌면 다른 점입니다.',
    ),
    _quadraticMc(
      question: '점 (0, 4)를 찍으면 어디에 있습니까?',
      answer: 2,
      options: const ['x축', 'y축', '원점', '제1사분면'],
      summary: '【적용공식】\nx=0, y≠0 → y축\n\n정답 y축\n한 줄: 가로는 그대로, 위로 4칸',
      explanation: 'x=0이므로 가로로 움직이지 않고, y=4이므로 위로 4칸입니다. 세로축 위의 점이고 사분면이 아닙니다.',
    ),
  ];

  /// M-FN-03 Lv1: 정비례·반비례·제곱 비례 개념 (기울기 그래프는 Lv4)
  List<MathProblem> _generateProportionalSlope(int count, {String? typeId}) {
    final rng = Random(levelIdSeed('M-FN-03') ^ 0x703);
    var pool = <MathProblem>[
      ..._proportionRelationConceptBank(),
      ..._fn03GeneratedVariants(),
    ];
    if (typeId != null) {
      pool = pool.where((p) => _fn03MatchesType(p, typeId)).toList();
    }
    pool.shuffle(rng);
    if (pool.isEmpty) return const [];
    final seen = <String>{};
    final unique = <MathProblem>[];
    for (final p in pool) {
      final wrapped = _fn03DualWrap(p);
      if (seen.add(wrapped.question)) unique.add(wrapped);
    }
    if (unique.length >= count) return unique.take(count).toList();
    return [for (var i = 0; i < count; i++) unique[i % unique.length]];
  }

  bool _fn03MatchesType(MathProblem p, String typeId) {
    final q = p.question;
    return switch (typeId) {
      'direct' => q.contains('정비례') && !q.contains('아닌') && !q.contains('반비례'),
      'not_direct' => q.contains('정비례') && q.contains('아닌'),
      'inverse' => q.contains('반비례'),
      'square' => q.contains('제곱'),
      _ => true,
    };
  }

  MathProblem _fn03DualWrap(MathProblem p) {
    final parsed = DualPaneText.tryParse(p.explanation);
    if (parsed != null && parsed.left.contains('【적용공식】')) return p;
    final right = (parsed?.right ?? p.explanation).trim();
    const rule =
        '정비례: y=ax, y/x 일정\n'
        '반비례: y=a/x, xy 일정\n'
        '제곱: y=ax², y/x² 일정\n'
        'y=ax+b (b≠0) 는 정비례 아님';
    return MathProblem(
      question: p.question,
      answer: p.answer,
      explanation: DualPaneText.encode('【적용공식】\n$rule', right),
      hint: p.hint ?? 'y/x, xy, y/x² 중 무엇이 일정한지 봅니다.',
      functionExtras: p.functionExtras,
      horizontalLayout: p.horizontalLayout,
      multipleChoiceGridLayout: false,
    );
  }

  /// 정비례·반비례·제곱 비례 개념 문제 은행 (상세 해설)
  List<MathProblem> _proportionRelationConceptBank() {
    final bank = <MathProblem>[];

    // ── 정비례 식 고르기 ──
    bank.add(
      _quadraticMc(
        question: '다음 중 y가 x에 정비례하는 관계는?',
        answer: 1,
        options: const ['y=3x', 'y=3x+1', 'y=3/x', 'y=3x²'],
        explanation:
            '【정비례】 y = a x (a≠0) 꼴입니다.\n'
            '· y=3x → a=3, 원점 통과, y/x=3 일정 → 정비례 ✓\n'
            '· y=3x+1 → b=1≠0, 원점 안 지남 → 정비례 아님 (일반 일차)\n'
            '· y=3/x → 반비례 (곱 xy=3)\n'
            '· y=3x² → 제곱에 비례\n\n'
            '【핵심】 정비례 ⟺ “x 2배면 y 2배” + 원점 + 직선.',
      ),
    );
    bank.add(
      _quadraticMc(
        question: '다음 중 정비례 관계가 아닌 것은?',
        answer: 2,
        options: const ['y=−2x', 'y=x−2', '거리=속력×시간(속력 일정)', '원가의 3배인 판매가'],
        explanation:
            '【정비례가 아닌 것】 y=x−2 는 y=1·x+(−2) 로 b≠0 입니다.\n'
            'x=0일 때 y=−2 ≠ 0 이므로 원점을 지나지 않아 정비례가 아닙니다.\n\n'
            '나머지:\n'
            '· y=−2x → a=−2 정비례 (우하향 직선)\n'
            '· 거리=속력×시간 → y=vt 꼴 정비례\n'
            '· 판매가=3×원가 → y=3x 정비례',
      ),
    );

    // ── 반비례 ──
    bank.add(
      _quadraticMc(
        question: '다음 중 y가 x에 반비례하는 관계는?',
        answer: 3,
        options: const ['y=5x', 'y=5x+2', 'y=12/x', 'y=x²'],
        explanation:
            '【반비례】 y = a/x 또는 x·y = a (a≠0, x≠0).\n'
            'y=12/x → xy=12 로 곱이 일정 → 반비례 ✓\n\n'
            '· y=5x → 정비례\n'
            '· y=5x+2 → 일반 일차 (정비례 아님)\n'
            '· y=x² → 제곱에 비례\n\n'
            '【특징】 x 2배 → y 1/2배, 그래프는 쌍곡선.',
      ),
    );
    bank.add(
      _quadraticMc(
        question: '넓이 24인 직사각형에서 가로를 x, 세로를 y라 할 때, y와 x의 관계는?',
        answer: 2,
        options: const ['정비례', '반비례', '제곱에 비례', '관계 없음'],
        explanation:
            '【상황】 넓이 = 가로 × 세로 = 24 이므로\n'
            '  x · y = 24 → y = 24/x\n\n'
            '곱이 일정하므로 y는 x에 반비례합니다.\n'
            '가로를 2배로 하면 세로는 1/2이 되어야 넓이가 유지됩니다.\n\n'
            '정비례(y=ax)나 제곱 비례(y=ax²)가 아닙니다.',
      ),
    );

    // ── 제곱에 비례 ──
    bank.add(
      _quadraticMc(
        question: '다음 중 y가 x의 제곱에 비례하는 관계는?',
        answer: 4,
        options: const ['y=4x', 'y=4/x', 'y=4x+1', 'y=4x²'],
        explanation:
            '【제곱에 비례】 y = a x² (a≠0).\n'
            'y=4x² → y/x² = 4 일정 → 제곱에 비례 ✓\n\n'
            '· y=4x → 정비례 (1차)\n'
            '· y=4/x → 반비례\n'
            '· y=4x+1 → 일반 일차\n\n'
            '【특징】 x 2배 → y 4배(=2²배). 그래프는 포물선.',
      ),
    );
    bank.add(
      _quadraticMc(
        question: '한 변의 길이가 x인 정사각형의 넓이 y에 대한 설명으로 옳은 것은?',
        answer: 1,
        options: const [
          'y는 x의 제곱에 비례한다',
          'y는 x에 정비례한다',
          'y는 x에 반비례한다',
          'y와 x는 관계없다',
        ],
        explanation:
            '【정사각형 넓이】 y = x × x = x²\n'
            '→ y = 1·x² 이므로 y는 x의 제곱에 비례합니다.\n\n'
            '변을 2배로 하면 넓이는 4배가 됩니다.\n'
            '정비례(y=ax)라면 2배만 되어야 하므로 정비례가 아닙니다.\n'
            '곱 xy가 일정한 것도 아니므로 반비례도 아닙니다.',
      ),
    );

    // ── 표로 관계 판별 ──
    bank.add(
      _quadraticMc(
        question:
            'x와 y의 대응이 다음과 같을 때 관계는?\n'
            'x: 1, 2, 3, 4\n'
            'y: 2, 4, 6, 8',
        answer: 1,
        options: const ['정비례', '반비례', '제곱에 비례', '일차(정비례 아님)'],
        explanation:
            '【표 판별】\n'
            'y/x = 2/1=2, 4/2=2, 6/3=2, 8/4=2 → 비 일정\n'
            '→ y = 2x (정비례)\n\n'
            '반비례면 xy가 일정해야 하는데\n'
            '1·2=2, 2·4=8 로 같지 않음.\n'
            '제곱 비례면 y/x² 일정이어야 하는데\n'
            '2/1=2, 4/4=1 로 다름.',
      ),
    );
    bank.add(
      _quadraticMc(
        question:
            'x와 y의 대응이 다음과 같을 때 관계는?\n'
            'x: 1, 2, 3, 4\n'
            'y: 12, 6, 4, 3',
        answer: 2,
        options: const ['정비례', '반비례', '제곱에 비례', '관계 없음'],
        explanation:
            '【표 판별】\n'
            'x·y = 1·12=12, 2·6=12, 3·4=12, 4·3=12\n'
            '곱이 일정 → y = 12/x (반비례)\n\n'
            'y/x는 12, 3, 4/3, 3/4 로 일정하지 않아 정비례 아님.\n'
            'y/x²도 일정하지 않아 제곱 비례 아님.',
      ),
    );
    bank.add(
      _quadraticMc(
        question:
            'x와 y의 대응이 다음과 같을 때 관계는?\n'
            'x: 1, 2, 3, 4\n'
            'y: 3, 12, 27, 48',
        answer: 3,
        options: const ['정비례', '반비례', '제곱에 비례', '반비례의 제곱'],
        explanation:
            '【표 판별】\n'
            'y/x² = 3/1=3, 12/4=3, 27/9=3, 48/16=3\n'
            '→ y = 3x² (제곱에 비례)\n\n'
            'y/x = 3, 6, 9, 12 로 일정하지 않음 → 정비례 아님\n'
            'xy = 3, 24, 81, 192 로 다름 → 반비례 아님\n\n'
            'x 2배(1→2)일 때 y 4배(3→12)인 것도 제곱 비례 특징.',
      ),
    );
    bank.add(
      _quadraticMc(
        question:
            'x와 y의 대응이 다음과 같을 때 관계는?\n'
            'x: 0, 1, 2, 3\n'
            'y: 5, 7, 9, 11',
        answer: 4,
        options: const ['정비례', '반비례', '제곱에 비례', '일차함수(정비례 아님)'],
        explanation:
            '【표 판별】\n'
            'x가 1 늘 때 y가 2씩 증가 → 기울기 2인 직선\n'
            'y = 2x + 5 꼴 (x=0일 때 y=5)\n\n'
            '원점을 지나지 않으므로 정비례가 아닙니다.\n'
            '일반 일차함수 y=mx+b (b=5≠0) 입니다.\n\n'
            '반비례·제곱 비례 표와도 맞지 않습니다.',
      ),
    );

    // ── 비례상수 ──
    bank.add(
      _quadraticMc(
        question: 'y가 x에 정비례하고 x=3일 때 y=12이다. 비례상수 a는? (y=ax)',
        answer: 2,
        options: const ['3', '4', '9', '12'],
        explanation:
            '【비례상수】 정비례 y = a x 에서 a = y/x.\n'
            'x=3, y=12 → a = 12/3 = 4\n'
            '식: y = 4x\n\n'
            '검산: x=3 → y=12 ✓\n'
            '의미: x가 1 늘 때 y는 4 증가.',
      ),
    );
    bank.add(
      _quadraticMc(
        question: 'y가 x에 반비례하고 x=4일 때 y=6이다. xy의 값(상수 a)은?',
        answer: 3,
        options: const ['6', '10', '24', '2/3'],
        explanation:
            '【반비례 상수】 y = a/x 이면 a = x·y.\n'
            'x=4, y=6 → a = 4×6 = 24\n'
            '식: y = 24/x\n\n'
            '검산: x=4 → y=6 ✓\n'
            'x=8이면 y=3 (곱 24 유지).',
      ),
    );
    bank.add(
      _quadraticMc(
        question: 'y가 x²에 비례하고 x=2일 때 y=20이다. y=ax² 에서 a는?',
        answer: 1,
        options: const ['5', '10', '20', '40'],
        explanation:
            '【제곱 비례 상수】 y = a x² 에서 a = y/x².\n'
            'x=2, y=20 → a = 20/4 = 5\n'
            '식: y = 5x²\n\n'
            '검산: x=2 → 5·4=20 ✓\n'
            'x=4이면 y=5·16=80 (x 2배 → y 4배).',
      ),
    );

    // ── 상황 문장 ──
    bank.add(
      _quadraticMc(
        question: '시속 60 km로 t시간 달렸을 때 이동 거리 s(km)의 관계는?',
        answer: 1,
        options: const [
          's가 t에 정비례',
          's가 t에 반비례',
          's가 t²에 비례',
          's와 t는 일차(정비례 아님)',
        ],
        explanation:
            '【상황】 s = 60 · t\n'
            '속력이 일정하면 거리 = 속력 × 시간 → s = 60t\n'
            '→ s는 t에 정비례 (원점: t=0이면 s=0).\n\n'
            '반비례면 곱이 일정해야 하고,\n'
            '제곱 비례면 s ∝ t² 이어야 합니다.',
      ),
    );
    bank.add(
      _quadraticMc(
        question: '일정한 일을 끝내는 데 필요한 일꾼 수 n과 걸리는 날 수 d의 관계는? (일 총량이 일정)',
        answer: 2,
        options: const ['정비례', '반비례', '제곱에 비례', '관계 없음'],
        explanation:
            '【상황】 (일꾼 수)×(날 수) ≈ 일의 총량(일정)\n'
            '  n · d = k → d = k/n\n\n'
            '일꾼이 2배면 걸리는 날은 약 1/2 → 반비례.\n'
            '정비례라면 일꾼이 늘수록 날도 늘어야 하므로 모순.',
      ),
    );
    bank.add(
      _quadraticMc(
        question: '개당 800원인 펜 x개의 가격 y원에 대한 설명으로 옳은 것은?',
        answer: 1,
        options: const [
          'y=800x (정비례)',
          'y=800/x (반비례)',
          'y=800x² (제곱 비례)',
          'y=800x+100 (정비례)',
        ],
        explanation:
            '【상황】 총액 = 단가 × 개수 → y = 800x\n'
            '정비례이며 비례상수(단가)는 800.\n\n'
            '배송비 등이 더해지면 y=800x+100 이 되어\n'
            '정비례가 아닙니다 (b≠0).\n'
            '반비례·제곱 비례 식과도 다릅니다.',
      ),
    );

    // ── 식 형태 매칭 ──
    bank.add(
      _quadraticMc(
        question: '“y는 x에 정비례한다”를 식으로 바르게 나타낸 것은? (a는 0이 아닌 상수)',
        answer: 1,
        options: const ['y=ax', 'y=a/x', 'y=ax²', 'y=ax+a'],
        explanation:
            '【기호】 “y가 x에 정비례” ⟺ y ∝ x ⟺ y = a x (a≠0).\n\n'
            '· y=a/x → 반비례\n'
            '· y=ax² → 제곱에 비례\n'
            '· y=ax+a = a(x+1) → 원점 안 지남, 정비례 아님',
      ),
    );
    bank.add(
      _quadraticMc(
        question: '“y는 x에 반비례한다”를 식으로 바르게 나타낸 것은? (a≠0)',
        answer: 2,
        options: const ['y=ax', 'xy=a', 'y=ax²', 'y=a−x'],
        explanation:
            '【기호】 “y가 x에 반비례” ⟺ y ∝ 1/x ⟺ y = a/x ⟺ x y = a.\n'
            '보기 xy=a 가 반비례의 정의와 같습니다.\n\n'
            'y=ax 는 정비례, y=ax² 는 제곱 비례,\n'
            'y=a−x 는 일차(기울기 −1, 절편 a).',
      ),
    );
    bank.add(
      _quadraticMc(
        question: '다음 중 그래프가 원점을 지나는 직선인 것은?',
        answer: 1,
        options: const ['정비례 y=ax', '반비례 y=a/x', 'y=ax+2', 'y=ax² (a>0)'],
        explanation:
            '【그래프 모양】\n'
            '· 정비례 y=ax → 원점 지나는 직선 ✓\n'
            '· 반비례 y=a/x → 쌍곡선 (축에 다가감, 원점 X)\n'
            '· y=ax+2 → 직선이지만 y절편 2, 원점 X\n'
            '· y=ax² → 포물선 (원점은 지나지만 직선 아님)',
      ),
    );

    // ── 오개념 잡기 ──
    bank.add(
      _quadraticMc(
        question: 'y=2x+3 에 대한 설명으로 옳은 것은?',
        answer: 3,
        options: const [
          'y는 x에 정비례한다',
          'y는 x에 반비례한다',
          '일차함수이지만 정비례는 아니다',
          'y는 x²에 비례한다',
        ],
        explanation:
            '【오개념】 y=2x+3 은 기울기 2, y절편 3인 일차함수입니다.\n'
            'x=0일 때 y=3 ≠ 0 이므로 원점을 지나지 않아\n'
            '정비례(y=ax)가 아닙니다.\n\n'
            '반비례도 제곱 비례도 아닙니다.\n'
            '“일차함수 = 정비례” 가 아님을 구분하세요.',
      ),
    );
    bank.add(
      _quadraticMc(
        question: 'x가 2배일 때 y도 2배가 되는 관계로 알맞은 것은?',
        answer: 1,
        options: const ['정비례', '반비례', '제곱에 비례', 'y=x+1'],
        explanation:
            '【배수 관계】\n'
            '· 정비례 y=ax: x→2x 이면 y→2y ✓\n'
            '· 반비례: x→2x 이면 y→y/2\n'
            '· 제곱 비례: x→2x 이면 y→4y\n'
            '· y=x+1: x=1→y=2, x=2→y=3 (2배 아님)\n\n'
            '“같이 2배”는 정비례의 대표 성질입니다.',
      ),
    );
    bank.add(
      _quadraticMc(
        question: 'x가 2배일 때 y가 4배가 되는 관계로 알맞은 것은?',
        answer: 3,
        options: const ['정비례', '반비례', '제곱에 비례', 'y=2x+1'],
        explanation:
            '【배수 관계】 제곱에 비례 y=ax²:\n'
            'x → 2x 이면 y → a(2x)² = 4 a x² = 4y\n'
            '→ y가 4배 ✓\n\n'
            '정비례는 2배, 반비례는 1/2배입니다.\n'
            'y=2x+1 은 배수가 일정하지 않습니다.',
      ),
    );

    // ── 값 구하기 응용 ──
    bank.add(
      _quadraticMc(
        question: 'y가 x에 정비례하고 x=2일 때 y=10이다. x=6일 때 y는?',
        answer: 3,
        options: const ['12', '20', '30', '60'],
        explanation:
            '【정비례 활용】 y=ax, a=y/x=10/2=5 → y=5x\n'
            'x=6 → y=5×6=30\n\n'
            '또는: x가 2→6 으로 3배이므로 y도 3배\n'
            '10×3=30.\n\n'
            '반비례였다면 3배일 때 y는 1/3이 됩니다.',
      ),
    );
    bank.add(
      _quadraticMc(
        question: 'y가 x에 반비례하고 x=3일 때 y=8이다. x=6일 때 y는?',
        answer: 2,
        options: const ['16', '4', '2', '24'],
        explanation:
            '【반비례 활용】 xy=a → a=3×8=24 → y=24/x\n'
            'x=6 → y=24/6=4\n\n'
            '또는: x가 2배(3→6)이므로 y는 1/2배\n'
            '8×(1/2)=4.\n\n'
            '정비례였다면 y=16이 됩니다.',
      ),
    );
    bank.add(
      _quadraticMc(
        question: 'y가 x²에 비례하고 x=1일 때 y=5이다. x=3일 때 y는?',
        answer: 4,
        options: const ['15', '20', '30', '45'],
        explanation:
            '【제곱 비례 활용】 y=ax², a=5/1=5 → y=5x²\n'
            'x=3 → y=5×9=45\n\n'
            '또는: x가 1→3 (3배)이면 y는 3²=9배\n'
            '5×9=45.\n\n'
            '정비례면 15, 반비례면 약 1.67이 됩니다.',
      ),
    );

    return bank;
  }

  /// 표·상수·값 구하기를 숫자만 바꿔 고유 문항을 늘린다.
  List<MathProblem> _fn03GeneratedVariants() {
    final bank = <MathProblem>[];
    final seen = <String>{};
    void add(MathProblem p) {
      if (seen.add(p.question)) bank.add(p);
    }

    for (final a in [2, 3, 4, 5, 6, 7, -2, -3, -4]) {
      final aLabel = a == -1 ? '-' : '$a';
      add(
        _quadraticMc(
          question: '다음 중 y가 x에 정비례하는 관계는?',
          answer: 1,
          options: [
            'y=${aLabel}x',
            'y=${aLabel}x+1',
            'y=$a/x',
            'y=${aLabel}x²',
          ],
          explanation: '정비례는 y=ax (a≠0) 꼴입니다. y=${aLabel}x 만 원점을 지나는 직선입니다.',
        ),
      );
      add(
        _quadraticMc(
          question: '다음 중 정비례 관계가 아닌 것은?',
          answer: 2,
          options: [
            'y=${aLabel}x',
            'y=${aLabel}x+${a.abs()}',
            'y=${2 * a}x',
            '거리=속력×시간(속력 일정)',
          ],
          explanation: 'y=${aLabel}x+${a.abs()} 는 b≠0 이라 원점을 지나지 않아 정비례가 아닙니다.',
        ),
      );
      add(
        _quadraticMc(
          question:
              'x와 y의 대응이 다음과 같을 때 관계는?\n'
              'x: 1, 2, 3, 4\n'
              'y: $a, ${2 * a}, ${3 * a}, ${4 * a}',
          answer: 1,
          options: const ['정비례', '반비례', '제곱에 비례', '일차(정비례 아님)'],
          explanation: 'y/x=$a 로 비가 일정하므로 y=${aLabel}x (정비례)입니다.',
        ),
      );
      final x2 = 3;
      final y2 = a * x2;
      add(
        _quadraticMc(
          question: 'y가 x에 정비례하고 x=2일 때 y=${2 * a}이다. x=$x2일 때 y는?',
          answer: 1,
          options: ['$y2', '${y2 + a}', '${2 * a}', '${a * 2 * x2}'],
          explanation: 'a=y/x=${2 * a}/2=$a 이므로 y=${aLabel}x, x=$x2 → y=$y2.',
        ),
      );
    }

    for (final k in [6, 8, 10, 12, 16, 18, 20, 24, 30, 36]) {
      add(
        _quadraticMc(
          question: '다음 중 y가 x에 반비례하는 관계는?',
          answer: 3,
          options: ['y=${k}x', 'y=${k}x+1', 'y=$k/x', 'y=${k}x²'],
          explanation: '반비례는 y=a/x 꼴입니다. y=$k/x 는 xy=$k 로 곱이 일정합니다.',
        ),
      );
      final pairs = <(int, int)>[
        (1, k),
        (2, k ~/ 2),
        if (k % 3 == 0) (3, k ~/ 3),
        if (k % 4 == 0) (4, k ~/ 4),
      ].where((e) => e.$2 != 0).take(4).toList();
      if (pairs.length >= 3) {
        final xs = pairs.map((e) => '${e.$1}').join(', ');
        final ys = pairs.map((e) => '${e.$2}').join(', ');
        add(
          _quadraticMc(
            question:
                'x와 y의 대응이 다음과 같을 때 관계는?\n'
                'x: $xs\n'
                'y: $ys',
            answer: 2,
            options: const ['정비례', '반비례', '제곱에 비례', '관계 없음'],
            explanation: 'xy=$k 로 곱이 일정하므로 반비례입니다.',
          ),
        );
      }
      final x0 = 2;
      final y0 = k ~/ 2;
      if (k % 2 == 0) {
        add(
          _quadraticMc(
            question: 'y가 x에 반비례하고 x=$x0일 때 y=$y0이다. x=${x0 * 2}일 때 y는?',
            answer: 2,
            options: ['${y0 * 2}', '${y0 ~/ 2}', '$k', '$y0'],
            explanation: 'xy=$k. x가 2배이면 y는 1/2배이므로 y=${y0 ~/ 2}입니다.',
          ),
        );
      }
    }

    for (final a in [2, 3, 4, 5, 6]) {
      add(
        _quadraticMc(
          question: '다음 중 y가 x의 제곱에 비례하는 관계는?',
          answer: 4,
          options: ['y=${a}x', 'y=$a/x', 'y=${a}x+1', 'y=${a}x²'],
          explanation: '제곱에 비례는 y=ax² 꼴입니다. y=${a}x² 에서 y/x²=$a 가 일정합니다.',
        ),
      );
      add(
        _quadraticMc(
          question:
              'x와 y의 대응이 다음과 같을 때 관계는?\n'
              'x: 1, 2, 3, 4\n'
              'y: $a, ${a * 4}, ${a * 9}, ${a * 16}',
          answer: 3,
          options: const ['정비례', '반비례', '제곱에 비례', '일차(정비례 아님)'],
          explanation: 'y/x²=$a 로 일정하므로 y=${a}x² (제곱에 비례)입니다.',
        ),
      );
      add(
        _quadraticMc(
          question: 'y가 x²에 비례하고 x=1일 때 y=$a이다. x=2일 때 y는?',
          answer: 1,
          options: ['${a * 4}', '${a * 2}', '$a', '${a * 8}'],
          explanation: 'y=${a}x² 이므로 x=2 → y=${a * 4}. x 2배이면 y는 4배입니다.',
        ),
      );
    }
    return bank;
  }

  List<MathProblem> _generateSlopeRanking(int count, {String? typeId}) {
    final rng = Random(levelIdSeed('M-FN-04') ^ 0xf04);
    const slopePool = [
      (5, 1, 1),
      (4, 1, 0),
      (3, 1, -2),
      (3, 2, 1),
      (2, 1, 2),
      (2, 3, -1),
      (1, 2, -1),
      (1, 3, 2),
      (1, 4, 3),
      (1, 5, -2),
      (-1, 5, 1),
      (-1, 3, 2),
      (-1, 2, 0),
      (-1, 1, 1),
      (-2, 1, -1),
      (-3, 2, 1),
      (-4, 1, 2),
      (-5, 1, -1),
      (-5, 2, 0),
    ];
    const asks = _SlopeRankAsk.values;
    final out = <MathProblem>[];
    var guard = 0;
    while (out.length < count && guard < count * 80) {
      guard++;
      final picked = <(int, int, int)>[];
      final usedSlopes = <String>{};
      var inner = 0;
      while (picked.length < 5 && inner < 80) {
        inner++;
        final cand = slopePool[rng.nextInt(slopePool.length)];
        if (cand.$2 == 0) continue;
        final key = '${cand.$1}/${cand.$2}';
        if (!usedSlopes.add(key)) continue;
        picked.add(cand);
      }
      if (picked.length < 5) continue;
      if (!_fn04SlopesDistinct(picked)) continue;

      final lines = <GraphLineDescriptor>[
        for (var i = 0; i < 5; i++)
          GraphLineDescriptor(
            index: i + 1,
            slopeNumerator: picked[i].$1,
            slopeDenominator: picked[i].$2,
            yIntercept: picked[i].$3,
          ),
      ];

      final ask = typeId == null
          ? asks[out.length % asks.length]
          : _fn04AskFromType(typeId);
      final criterion = ask.criterion;
      final signed = _sortLinesForSlopeRank(
        lines,
        SlopeRankCriterion.signedRank,
      );
      final byAbs = _sortLinesForSlopeRank(
        lines,
        SlopeRankCriterion.absoluteLargest,
      );
      late final GraphLineDescriptor target;
      late String question;
      late String formula;
      late final String right;
      switch (ask) {
        case _SlopeRankAsk.largest:
        case _SlopeRankAsk.closestToPosY:
          target = signed.first;
          question = ask == _SlopeRankAsk.closestToPosY
              ? '좌표평면의 ①~⑤ 직선 중 +y축 방향에 가장 가까운 우상향 직선은?'
              : '좌표평면의 ①~⑤ 직선 중 기울기가 가장 큰 직선은?';
          formula =
              '기울기 큰 순: −y축 가파른 우하향에서 반시계로 +y축 가파른 우상향\n'
              '우상향(양수)이 우하향(음수)보다 크다';
          right =
              '가장 가파른 직선이 아닙니다. +y축에 가까운 우상향이 가장 큰 기울기입니다. '
              '우하향은 아무리 가파라도 음수라서 우상향보다 작습니다.\n'
              '정답: ${graphChoiceMark(target.index)}';
        case _SlopeRankAsk.smallest:
        case _SlopeRankAsk.closestToNegY:
          target = signed.last;
          question = ask == _SlopeRankAsk.closestToNegY
              ? '좌표평면의 ①~⑤ 직선 중 −y축 방향에 가장 가까운 우하향 직선은?'
              : '좌표평면의 ①~⑤ 직선 중 기울기가 가장 작은 직선은?';
          formula = '가장 작은 기울기 = 가장 가파른 우하향 (−y축에 가까움)';
          right =
              '가장 작은 기울기는 가장 큰 음수입니다. 그래프에서는 −y축에 가까운 가파른 우하향입니다.\n'
              '정답: ${graphChoiceMark(target.index)}';
        case _SlopeRankAsk.nthLargest:
          final rank = 2 + rng.nextInt(3);
          target = signed[rank - 1];
          question = '좌표평면의 ①~⑤ 직선 중 기울기가 $rank번째로 큰 직선은?';
          formula = '−y축에서 반시계로 돌릴수록 기울기가 커진다';
          right =
              '가파른 우하향 → 완만한 우하향 → 완만한 우상향 → 가파른 우상향 순으로 기울기가 커집니다. '
              '$rank번째: ${graphChoiceMark(target.index)}\n'
              '정답: ${graphChoiceMark(target.index)}';
        case _SlopeRankAsk.nthSmallest:
          final rank = 2 + rng.nextInt(2);
          target = signed[signed.length - rank];
          question = '좌표평면의 ①~⑤ 직선 중 기울기가 $rank번째로 작은 직선은?';
          formula = '기울기가 작은 순 = 가파른 우하향에서 완만해지는 방향';
          right =
              '가장 작은 쪽은 −y축에 가까운 우하향입니다. $rank번째로 작은 직선은 ${graphChoiceMark(target.index)}입니다.\n'
              '정답: ${graphChoiceMark(target.index)}';
        case _SlopeRankAsk.absLargest:
        case _SlopeRankAsk.steepest:
        case _SlopeRankAsk.closestToY:
          target = byAbs.first;
          question = ask == _SlopeRankAsk.steepest
              ? '좌표평면의 ①~⑤ 직선 중 가장 가파른 직선은?'
              : ask == _SlopeRankAsk.closestToY
              ? '좌표평면의 ①~⑤ 직선 중 y축에 가장 가까운 직선은?'
              : '좌표평면의 ①~⑤ 직선 중 기울기의 절댓값이 가장 큰 직선은?';
          formula = '가파른 정도 = |m|. 부호는 보지 않고 세로에 가까운 직선을 고른다';
          right =
              '우상향·우하향과 관계없이 가장 가파른 직선이 |m|이 가장 큽니다.\n'
              '정답: ${graphChoiceMark(target.index)}';
        case _SlopeRankAsk.absSmallest:
        case _SlopeRankAsk.gentlest:
        case _SlopeRankAsk.closestToX:
          target = byAbs.last;
          question = ask == _SlopeRankAsk.gentlest
              ? '좌표평면의 ①~⑤ 직선 중 가장 완만한 직선은?'
              : ask == _SlopeRankAsk.closestToX
              ? '좌표평면의 ①~⑤ 직선 중 x축에 가장 가까운 직선은?'
              : '좌표평면의 ①~⑤ 직선 중 기울기의 절댓값이 가장 작은 직선은?';
          formula = '완만함 = |m| 최소 = x축에 가장 가까운 직선';
          right =
              '가장 완만한 직선은 수평에 가깝습니다. |m|이 가장 작고, 우상향인지 우하향인지는 관계없습니다.\n'
              '정답: ${graphChoiceMark(target.index)}';
      }

      if (!_fn04UniqueTarget(lines, target, criterion)) continue;
      final sig =
          '$question|${target.index}|${lines.map((l) => '${l.slopeNumerator}/${l.slopeDenominator}:${l.yIntercept}').join(';')}';
      if (out.any(
        (p) =>
            '${p.question}|${p.answer}|${(p.functionExtras?.graphLines ?? const []).map((l) => '${l.slopeNumerator}/${l.slopeDenominator}:${l.yIntercept}').join(';')}' ==
            sig,
      )) {
        continue;
      }

      out.add(
        MathProblem(
          question: question,
          answer: '${target.index}',
          explanation: HighGeometryExplanation.build(
            formula: formula,
            steps: const [
              '우상향(양수)과 우하향(음수)을 나눈다',
              '묻는 것이 m인지 |m|(가파름)인지 본다',
              '그래프에서 가파른 정도와 방향을 비교한다',
            ],
            solutionSteps: right,
            tips: const [
              '기울기가 크다와 더 가파르다는 다릅니다.',
              '세로 직선은 기울기가 없어 이 단계에 넣지 않습니다.',
            ],
          ),
          functionExtras: FunctionProblemExtras(
            kind: FunctionQuizKind.slopeRank,
            graphLines: lines,
            slopeRankCriterion: criterion,
          ),
        ),
      );
    }
    return out;
  }

  _SlopeRankAsk _fn04AskFromType(String typeId) => switch (typeId) {
    'largest' => _SlopeRankAsk.largest,
    'smallest' => _SlopeRankAsk.smallest,
    'nth_large' => _SlopeRankAsk.nthLargest,
    'steepest' => _SlopeRankAsk.steepest,
    'gentlest' => _SlopeRankAsk.gentlest,
    'closest_x' => _SlopeRankAsk.closestToX,
    _ => _SlopeRankAsk.largest,
  };

  bool _fn04SlopesDistinct(List<(int, int, int)> picked) {
    final hasPos = picked.any((s) => s.$1.sign == s.$2.sign);
    final hasNeg = picked.any((s) => s.$1.sign != s.$2.sign && s.$1 != 0);
    if (!hasPos || !hasNeg) return false;
    for (var i = 0; i < picked.length; i++) {
      for (var j = i + 1; j < picked.length; j++) {
        final a = picked[i];
        final b = picked[j];
        final diff = (a.$1 * b.$2 - b.$1 * a.$2).abs();
        final den = a.$2.abs() * b.$2.abs();
        if (diff * 5 < den * 2) return false;
      }
    }
    return true;
  }

  bool _fn04UniqueTarget(
    List<GraphLineDescriptor> lines,
    GraphLineDescriptor target,
    SlopeRankCriterion criterion,
  ) {
    final sorted = _sortLinesForSlopeRank(lines, criterion);
    final same = sorted.where((l) {
      return switch (criterion) {
        SlopeRankCriterion.signedRank =>
          compareSlopes(
                l.slopeNumerator,
                l.slopeDenominator,
                target.slopeNumerator,
                target.slopeDenominator,
              ) ==
              0,
        SlopeRankCriterion.absoluteLargest ||
        SlopeRankCriterion.closestToYAxis ||
        SlopeRankCriterion.closestToXAxis =>
          compareAbsoluteSlopes(
                l.slopeNumerator,
                l.slopeDenominator,
                target.slopeNumerator,
                target.slopeDenominator,
              ) ==
              0,
      };
    });
    return same.length == 1;
  }

  List<GraphLineDescriptor> _sortLinesForSlopeRank(
    List<GraphLineDescriptor> lines,
    SlopeRankCriterion criterion,
  ) {
    final sorted = List<GraphLineDescriptor>.from(lines)
      ..sort((a, b) {
        final cmp = switch (criterion) {
          SlopeRankCriterion.signedRank => compareSlopes(
            b.slopeNumerator,
            b.slopeDenominator,
            a.slopeNumerator,
            a.slopeDenominator,
          ),
          SlopeRankCriterion.absoluteLargest ||
          SlopeRankCriterion.closestToYAxis => compareAbsoluteSlopes(
            b.slopeNumerator,
            b.slopeDenominator,
            a.slopeNumerator,
            a.slopeDenominator,
          ),
          SlopeRankCriterion.closestToXAxis => compareAbsoluteSlopes(
            a.slopeNumerator,
            a.slopeDenominator,
            b.slopeNumerator,
            b.slopeDenominator,
          ),
        };
        if (cmp != 0) return cmp;
        return a.index.compareTo(b.index);
      });
    return sorted;
  }

  List<MathProblem> _generateLinearIdentify(int count, {String? typeId}) {
    final rng = Random(levelIdSeed('M-FN-05') ^ 0x5f05);
    final out = <MathProblem>[];
    final seen = <String>{};
    void add(MathProblem p) {
      if (out.length >= count) return;
      if (seen.add(p.question)) out.add(p);
    }

    bool keep(MathProblem p) => typeId == null || _fn05MatchesType(p, typeId);
    final curated = [
      for (final p in _fn05Curated(rng))
        if (keep(p)) p,
    ];
    final variants = <MathProblem>[];
    var i = 0;
    while (variants.length < count * 3 && i < count * 40) {
      final p = _fn05Variant(rng, i);
      i++;
      if (keep(p)) variants.add(p);
    }
    final merged = <MathProblem>[];
    var ci = 0;
    var vi = 0;
    while (ci < curated.length || vi < variants.length) {
      if (vi < variants.length) merged.add(variants[vi++]);
      if (vi < variants.length) merged.add(variants[vi++]);
      if (ci < curated.length) merged.add(curated[ci++]);
    }
    for (final p in merged) {
      add(p);
      if (out.length >= count) return out;
    }
    return out;
  }

  bool _fn05MatchesType(MathProblem p, String typeId) {
    final q = p.question;
    return switch (typeId) {
      'plain' =>
        q.contains('일차함수인 것은') && !q.contains('x²') && !q.contains('현재 온도'),
      'expand' => q.contains('x²') || q.contains('정리하면'),
      'inverse' => q.contains('/x') || q.contains('반비례'),
      'direct_vs_linear' => q.contains('정비례이면서') || q.contains('정비례는 아니다'),
      'situation' =>
        q.contains('온도') || q.contains('정사각형') || q.contains('직사각형'),
      _ => true,
    };
  }

  List<MathProblem> _fn05Curated(Random rng) => [
    _fn05Mc(
      stem: '다음 중 y가 x의 일차함수인 것은?',
      options: const ['y=3x²+1', 'y=4/x', 'y=−2x+5', 'y=7'],
      answer: 3,
      formula:
          '일차함수: 정리한 식이 y=ax+b 이고 a≠0\n'
          'x의 차수가 1로만 남아야 한다',
      right:
          'y=−2x+5는 y=ax+b 꼴이고 x의 계수 −2가 0이 아니므로 일차함수입니다. '
          'y=3x²+1은 x²항이 남고, y=4/x는 반비례이며, y=7은 상수입니다.',
      rng: rng,
    ),
    _fn05Mc(
      stem: 'y=12/x에 대한 설명으로 옳은 것은?',
      options: const [
        '정비례이면서 일차함수이다.',
        '일차함수이지만 정비례는 아니다.',
        '반비례이며 일차함수가 아니다.',
        'x의 이차함수이다.',
      ],
      answer: 3,
      formula: 'y=a/x → 곱 xy=a 일정 → 반비례\n일차함수는 y=ax+b (a≠0)',
      right: 'y=12/x는 xy=12이므로 반비례입니다. x가 분모에 있어 y=ax+b 꼴이 아니므로 일차함수가 아닙니다.',
      rng: rng,
    ),
    _fn05Mc(
      stem: '다음 중 y가 x의 일차함수인 것은?',
      options: const ['y=x²+4x−(x²+1)', 'y=x²+4x−(x+1)', 'y=5/x+2', 'y=x²+3'],
      answer: 1,
      formula: 'x²이 보여도 먼저 정리한다. 최종이 y=ax+b, a≠0이면 일차함수',
      right:
          'y=x²+4x−(x²+1)=4x−1이므로 일차함수입니다. '
          'y=x²+4x−(x+1)은 x²이 남고, y=5/x+2는 1/x가 남으며, y=x²+3도 x²이 남습니다.',
      rng: rng,
    ),
    _fn05Mc(
      stem: 'y=2x²+3x−(2x²−5)에 대한 설명으로 옳은 것은?',
      options: const [
        'x²이 있으므로 무조건 이차함수이다.',
        '정리하면 일차함수가 된다.',
        '반비례 관계이다.',
        '함수가 아니다.',
      ],
      answer: 2,
      formula: '괄호 앞의 −를 분배한 뒤 동류항을 정리한다',
      right: 'y=2x²+3x−(2x²−5)=3x+5입니다. 처음에는 x²이 보이지만 서로 없어져 일차함수입니다.',
      rng: rng,
    ),
    _fn05Mc(
      stem: '다음 식을 정리했을 때 y가 x의 일차함수가 아닌 것은?',
      options: const [
        'y=x²+2x−x²+3',
        'y=3x²+x−(3x²−2)',
        'y=2x²+5x−(x²+1)',
        'y=4x²+2x−4x²',
      ],
      answer: 3,
      formula: '각 식을 끝까지 정리한 뒤 x²이 남는지 본다',
      right:
          'y=x²+2x−x²+3=2x+3, y=3x²+x−(3x²−2)=x+2, y=4x²+2x−4x²=2x로 모두 일차함수입니다. '
          'y=2x²+5x−(x²+1)=x²+5x−1로 x²이 남습니다.',
      rng: rng,
    ),
    _fn05Mc(
      stem: '다음 중 y가 x의 일차함수인 것은?',
      options: const ['y=3(x+2)−x', 'y=x(x+2)', 'y=6/x+1', 'y=x²−x'],
      answer: 1,
      formula: '분배·전개한 뒤 y=ax+b, a≠0인지 확인한다',
      right:
          'y=3(x+2)−x=2x+6이므로 일차함수입니다. '
          'y=x(x+2)는 x²+2x이고, y=6/x+1은 1/x가 남으며, y=x²−x도 x²이 남습니다.',
      rng: rng,
    ),
    _fn05Mc(
      stem: 'y=3x+4에 대한 설명으로 옳은 것은?',
      options: const [
        '정비례이면서 일차함수이다.',
        '일차함수이지만 정비례는 아니다.',
        '반비례 관계이다.',
        '일차함수가 아니다.',
      ],
      answer: 2,
      formula: 'y=ax+b (a≠0) → 일차함수\ny=ax (b=0) → 정비례이면서 일차',
      right: 'y=3x+4는 y=ax+b 꼴이므로 일차함수입니다. b=4≠0이므로 y=ax 꼴의 정비례는 아닙니다.',
      rng: rng,
    ),
    _fn05Mc(
      stem: 'y=−5x에 대한 설명으로 옳은 것은?',
      options: const [
        '정비례이면서 일차함수이다.',
        '일차함수이지만 정비례는 아니다.',
        '반비례이다.',
        '일차함수가 아니다.',
      ],
      answer: 1,
      formula: 'y=ax (a≠0) → 정비례이면서 일차함수 (b=0)',
      right: 'y=−5x는 y=ax 꼴이므로 정비례입니다. y=−5x+0으로 나타낼 수 있으므로 일차함수이기도 합니다.',
      rng: rng,
    ),
    _fn05Mc(
      stem: '다음 중 y가 x의 일차함수인 것은?',
      options: const [
        '현재 온도가 5℃이고 매분 2℃씩 올라갈 때 x분 후의 온도가 y℃이다.',
        '한 변의 길이가 x인 정사각형의 넓이가 y이다.',
        '넓이가 24인 직사각형의 가로가 x, 세로가 y이다.',
        '한 변의 길이가 x인 정육면체의 부피가 y이다.',
      ],
      answer: 1,
      formula: '상황을 식으로 나타낸 뒤 y=ax+b, a≠0인지 본다',
      right:
          '현재 온도가 5℃이고 매분 2℃씩 올라가면 y=2x+5이므로 일차함수입니다. '
          '정사각형의 넓이는 y=x², 넓이가 24인 직사각형의 세로는 y=24/x, 정육면체의 부피는 y=x³입니다.',
      rng: rng,
    ),
    _fn05Mc(
      stem: '다음 중 x에 대한 y의 함수이지만 일차함수는 아닌 것은?',
      options: const [
        'y=2x+1',
        'y=−3x',
        'y=x²',
        '점 (x, y)가 y=x 또는 y=−x 위에 있다.',
      ],
      answer: 3,
      formula: '함수: x 하나 → y 하나\n일차함수: 그 관계가 y=ax+b, a≠0',
      right:
          'y=x²은 x 하나를 정하면 y 하나가 정해져 함수이지만, 차수가 2이므로 일차함수가 아닙니다. '
          '점 (x, y)가 y=x 또는 y=−x 위에 있으면 같은 x에 y가 둘일 수 있어 함수가 아닙니다.',
      rng: rng,
    ),
    _fn05Mc(
      stem: '다음 중 x에 대한 y의 함수가 아닌 것은?',
      options: const [
        'y=2x+1',
        'y=x²',
        'y=4/x, x≠0',
        '점 (x, y)가 y=2x 또는 y=−x 위에 있다.',
      ],
      answer: 4,
      formula: '한 x에 y가 둘 이상이면 함수가 아니다',
      right:
          '점 (x, y)가 y=2x 또는 y=−x 위에 있으면 x=1일 때 y가 둘이 될 수 있어 함수가 아닙니다. '
          'y=2x+1은 일차함수, y=x²은 함수이지만 일차가 아니고, y=4/x는 반비례 함수입니다.',
      rng: rng,
    ),
    _fn05Mc(
      stem: '다음 중 식에 x²이 들어 있지만 정리하면 일차함수가 되는 것은?',
      options: const ['y=x²+5', 'y=x²+3x−(x²−2)', 'y=2x²−x', 'y=x²+1/x'],
      answer: 2,
      formula: '같은 x²항이 서로 없어지는지 확인한다',
      right: 'y=x²+3x−(x²−2)=3x+2이므로 일차함수입니다. x²이 보인다는 이유만으로 바로 판단하지 않습니다.',
      rng: rng,
    ),
  ];

  MathProblem _fn05Variant(Random rng, int serial) {
    final a = 2 + rng.nextInt(6);
    final b = 1 + rng.nextInt(6);
    final c = 1 + rng.nextInt(5);
    final k = 2 + rng.nextInt(8);
    final linearTail = a - 1 == 1 ? 'x' : '${a - 1}x';
    final odd = 2 * c - 1;
    switch (serial % 12) {
      case 0:
        return _fn05Mc(
          stem: '다음 중 y가 x의 일차함수인 것은?',
          options: ['y=${a}x²+$c', 'y=$k/x', 'y=−${a}x+$b', 'y=$b'],
          answer: 3,
          formula: '정리한 식이 y=ax+b 이고 a≠0이면 일차함수',
          right:
              '정답 3. y=−${a}x+$b는 y=ax+b 꼴이고 a≠0입니다. '
              'x², 1/x, 상수는 일차함수가 아닙니다.',
          rng: rng,
        );
      case 1:
        return _fn05Mc(
          stem: 'y=$k/x에 대한 설명으로 옳은 것은?',
          options: const [
            '정비례이면서 일차함수이다.',
            '일차함수이지만 정비례는 아니다.',
            '반비례이며 일차함수가 아니다.',
            'x의 이차함수이다.',
          ],
          answer: 3,
          formula: 'y=a/x → 반비례, 일차함수 아님',
          right: '정답 3. y=$k/x는 xy=$k이므로 반비례입니다. x가 분모에 있어 일차함수가 아닙니다.',
          rng: rng,
        );
      case 2:
        return _fn05Mc(
          stem: '다음 중 y가 x의 일차함수인 것은?',
          options: [
            'y=${a}x²+${b}x−(${a}x²+$c)',
            'y=${a}x²+${b}x−(x+$c)',
            'y=$k/x+$c',
            'y=x²+$c',
          ],
          answer: 1,
          formula: 'x²이 보여도 먼저 정리한다',
          right:
              '정답 1. y=${a}x²+${b}x−${a}x²−$c=${b}x−$c이므로 일차함수입니다. '
              '나머지 보기는 x² 또는 1/x가 남습니다.',
          rng: rng,
        );
      case 3:
        return _fn05Mc(
          stem: 'y=${a}x²+${b}x−(${a}x²−$c)에 대한 설명으로 옳은 것은?',
          options: const [
            'x²이 있으므로 무조건 이차함수이다.',
            '정리하면 일차함수가 된다.',
            '반비례 관계이다.',
            '함수가 아니다.',
          ],
          answer: 2,
          formula: '괄호 앞의 −를 분배한 뒤 동류항을 정리한다',
          right: '정답 2. y=${a}x²+${b}x−${a}x²+$c=${b}x+$c이므로 일차함수입니다.',
          rng: rng,
        );
      case 4:
        return _fn05Mc(
          stem: 'y=${a}x+$b에 대한 설명으로 옳은 것은?',
          options: const [
            '정비례이면서 일차함수이다.',
            '일차함수이지만 정비례는 아니다.',
            '반비례 관계이다.',
            '일차함수가 아니다.',
          ],
          answer: 2,
          formula: 'b≠0이면 일차함수이지만 정비례는 아니다',
          right: '정답 2. y=${a}x+$b는 일차함수입니다. b=$b≠0이므로 정비례는 아닙니다.',
          rng: rng,
        );
      case 5:
        return _fn05Mc(
          stem: 'y=−${a}x에 대한 설명으로 옳은 것은?',
          options: const [
            '정비례이면서 일차함수이다.',
            '일차함수이지만 정비례는 아니다.',
            '반비례이다.',
            '일차함수가 아니다.',
          ],
          answer: 1,
          formula: 'y=ax (a≠0) → 정비례이면서 일차함수',
          right: '정답 1. y=−${a}x는 y=ax 꼴이므로 정비례이면서 일차함수입니다.',
          rng: rng,
        );
      case 6:
        return _fn05Mc(
          stem: '다음 중 y가 x의 일차함수인 것은?',
          options: ['y=${a}(x+$c)−x', 'y=x(x+$c)', 'y=$k/x+1', 'y=x²−${b}x'],
          answer: 1,
          formula: '분배한 뒤 y=ax+b, a≠0인지 확인한다',
          right:
              '정답 1. y=${a}x+${a * c}−x=${a - 1}x+${a * c}이므로 일차함수입니다. '
              'x의 계수는 0이 아닙니다.',
          rng: rng,
        );
      case 7:
        return _fn05Mc(
          stem: '다음 중 식에 x²이 들어 있지만 정리하면 일차함수가 되는 것은?',
          options: [
            'y=x²+$c',
            'y=${a}x²+${b}x−(${a}x²−$c)',
            'y=${a}x²−x',
            'y=x²+$k/x',
          ],
          answer: 2,
          formula: '같은 x²항이 서로 없어지는지 확인한다',
          right: '정답 2. y=${a}x²+${b}x−${a}x²+$c=${b}x+$c이므로 일차함수입니다.',
          rng: rng,
        );
      case 8:
        return _fn05Mc(
          stem: '다음 중 y가 x의 일차함수인 것은?',
          options: ['y=(x+$c)²−x²', 'y=(x+$c)(x+$b)', 'y=$k/x', 'y=x²+$b'],
          answer: 1,
          formula: '제곱을 전개한 뒤 x²이 서로 없어지는지 본다',
          right:
              'y=(x+$c)²−x²=${2 * c}x+${c * c}이므로 일차함수입니다. '
              'y=(x+$c)(x+$b)와 y=x²+$b는 x²이 남고, y=$k/x는 반비례입니다.',
          rng: rng,
        );
      case 9:
        return _fn05Mc(
          stem: '다음 중 정리하면 y가 x의 일차함수가 아닌 것은?',
          options: [
            'y=(x+$c)²−x²',
            'y=${a}x+$b',
            'y=(x+$c)(x−$c)−x²',
            'y=−${a}x',
          ],
          answer: 3,
          formula: '전개한 뒤 y=ax+b, a≠0인지 확인한다',
          right:
              'y=(x+$c)²−x²=${2 * c}x+${c * c}, y=${a}x+$b, y=−${a}x는 일차함수입니다. '
              'y=(x+$c)(x−$c)−x²=−${c * c}로 x의 항이 없어 상수함수입니다.',
          rng: rng,
        );
      case 10:
        return _fn05Mc(
          stem: '다음 중 y가 x의 일차함수인 것은?',
          options: [
            'y=$a(x+$c)−$linearTail',
            'y=(x+$b)²',
            'y=$k/(x+$c)',
            'y=x³+$b',
          ],
          answer: 1,
          formula: '분배한 뒤 x의 차수가 1로만 남는지 본다',
          right:
              'y=$a(x+$c)−$linearTail=x+${a * c}이므로 일차함수입니다. '
              'y=(x+$b)²은 이차, y=$k/(x+$c)는 반비례, y=x³+$b는 삼차입니다.',
          rng: rng,
        );
      case 11:
        return _fn05Mc(
          stem: '다음 중 식에 x²이 들어 있지만 정리하면 일차함수가 되는 것은?',
          options: [
            'y=(x+$c)²−(x²+${odd}x)',
            'y=(x+$c)²',
            'y=$k/x+$b',
            'y=${a}x²+$b',
          ],
          answer: 1,
          formula: '괄호를 전개한 뒤 동류항을 정리한다',
          right:
              'y=(x+$c)²−(x²+${odd}x)=x+${c * c}이므로 일차함수입니다. '
              'y=(x+$c)²과 y=${a}x²+$b는 x²이 남고, y=$k/x+$b는 1/x가 남습니다.',
          rng: rng,
        );
      default:
        return _fn05Mc(
          stem: '다음 중 y가 x의 일차함수인 것은?',
          options: ['y=${a}x²+$c', 'y=$k/x', 'y=−${a}x+$b', 'y=$b'],
          answer: 3,
          formula: '정리한 식이 y=ax+b 이고 a≠0이면 일차함수',
          right:
              'y=−${a}x+$b는 y=ax+b 꼴이고 a≠0입니다. '
              'x², 1/x, 상수는 일차함수가 아닙니다.',
          rng: rng,
        );
    }
  }

  MathProblem _fn05Mc({
    required String stem,
    required List<String> options,
    required int answer,
    required String formula,
    required String right,
    required Random rng,
  }) {
    final correctText = options[answer - 1];
    final unique = <String>[];
    for (final o in options) {
      if (!unique.contains(o)) unique.add(o);
    }
    if (!unique.contains(correctText)) unique.insert(0, correctText);
    final four = unique.take(4).toList();
    if (!four.contains(correctText)) {
      four
        ..removeLast()
        ..insert(0, correctText);
    }
    four.shuffle(rng);
    final idx = four.indexOf(correctText) + 1;
    final cleaned = right.replaceFirst(RegExp(r'^정답 \d+\.\s*'), '');
    final q = StringBuffer('$stem\n(답: 번호 1~4)');
    for (var i = 0; i < four.length; i++) {
      q.write('\n${i + 1}. ${four[i]}');
    }
    return MathProblem(
      question: q.toString(),
      answer: '$idx',
      explanation: HighGeometryExplanation.build(
        formula: formula,
        steps: const ['식을 정리한다', 'x²이나 1/x가 남는지 본다', 'y=ax+b, a≠0인지 확인한다'],
        solutionSteps: '정답: $idx\n$cleaned',
        tips: const ['겉모습의 x²만 보고 판단하지 않습니다.', '정비례 y=ax는 일차함수의 특수한 경우입니다.'],
      ),
      hint: '식을 정리한 뒤 x가 1차로만 남는지 봅니다.',
      functionExtras: const FunctionProblemExtras(
        kind: FunctionQuizKind.linearIdentify,
      ),
    );
  }

  List<MathProblem> _generateSlopeWithIntercept(int count, {String? typeId}) {
    final rng = Random(levelIdSeed('M-FN-06') ^ 0xf06);
    final out = <MathProblem>[];
    final seen = <String>{};
    void add(MathProblem? p) {
      if (p == null || out.length >= count) return;
      if (seen.add(p.question)) out.add(p);
    }

    bool allow(String t) => typeId == null || typeId == t;
    var guard = 0;
    if (allow('two_point')) {
      while (out.length < 5 && out.length < count && guard < 80) {
        guard++;
        add(_fn06TwoPointFromLattice(rng, showGraph: true));
      }
    }
    for (final p in _fn06Curated()) {
      if (typeId == null || _fn06MatchesType(p, typeId)) add(p);
      if (out.length >= count) return out;
    }
    var i = 0;
    while (out.length < count && i < count * 40) {
      if (allow('two_point')) {
        add(_fn06TwoPointFromLattice(rng, showGraph: false));
      }
      if (allow('equation')) add(_fn06FromEquation(rng));
      if (allow('delta')) add(_fn06FromDelta(rng));
      if (allow('parallel')) add(_fn06Parallel(rng));
      i++;
    }
    return out;
  }

  bool _fn06MatchesType(MathProblem p, String typeId) {
    final q = p.question;
    return switch (typeId) {
      'two_point' => q.contains('두 점'),
      'equation' => q.contains('y=') && !q.contains('두 일차함수'),
      'delta' => q.contains('증가할 때'),
      'parallel' => q.contains('두 일차함수'),
      _ => true,
    };
  }

  List<MathProblem> _fn06Curated() => [
    _fn06TwoPointCoords(const GridPoint(-7, 5), const GridPoint(-6, 4)),
    _fn06TwoPointCoords(const GridPoint(-6, 1), const GridPoint(-4, 0)),
    _fn06TwoPointCoords(const GridPoint(-6, -5), const GridPoint(-3, -3)),
    _fn06TwoPointCoords(const GridPoint(1, 3), const GridPoint(4, 12)),
    _fn06TwoPointCoords(const GridPoint(-4, -1), const GridPoint(2, 2)),
    _fn06TwoPointCoords(const GridPoint(-2, 7), const GridPoint(3, -3)),
    _fn06EquationSlope('y=−3x+5', '-3', 'y=−3x+5에서 x의 계수 m이 −3이므로 기울기는 −3입니다.'),
    _fn06EquationSlope(
      'y=5−2x',
      '-2',
      '식을 y=−2x+5로 정리하면 x의 계수가 −2입니다. 따라서 기울기는 −2입니다.',
    ),
    _fn06SlopeProblem(
      question:
          '두 일차함수 y=4x+3, y=4x−7의 기울기를 구하세요.\n'
          '(같은 값이면 그 수를 쓰세요. 기약분수 또는 정수)',
      answer: '4',
      formula: 'y=mx+b에서 m이 기울기. m이 같으면 평행',
      right: '두 식 모두 x의 계수가 4이므로 기울기는 4입니다. y절편은 달라도 기울기가 같으므로 두 그래프는 평행합니다.',
    ),
    _fn06SlopeProblem(
      question:
          'x가 4만큼 증가할 때 y가 6만큼 감소하는 직선의 기울기를 구하세요.\n'
          '(기약분수 또는 정수)',
      answer: '-3/2',
      formula: '기울기 m = (y의 변화량)/(x의 변화량)',
      right: 'x의 변화량은 4, y의 변화량은 −6입니다. m=−6/4=−3/2입니다.',
    ),
  ];

  MathProblem? _fn06TwoPointFromLattice(Random rng, {required bool showGraph}) {
    const slopes = [
      (1, 1),
      (2, 1),
      (3, 1),
      (-1, 1),
      (-2, 1),
      (-3, 1),
      (1, 2),
      (3, 2),
      (-1, 2),
      (2, 3),
      (-2, 3),
      (1, 3),
      (-1, 3),
      (4, 3),
      (5, 2),
    ];
    final (num, den) = slopes[rng.nextInt(slopes.length)];
    final b = (rng.nextInt(4) + 1) * (rng.nextBool() ? 1 : -1);
    final lattice = latticePointsOnLine(
      slopeNumerator: num,
      slopeDenominator: den,
      yIntercept: b,
      gridMax: _gridMax,
    );
    if (lattice.length < 3) return null;
    final hintPair = pickDeltaHintPair(lattice);
    if (hintPair == null) return null;
    final (p1, p2) = hintPair;
    return _fn06TwoPointCoords(
      p1,
      p2,
      showGraph: showGraph,
      slopeNum: num,
      slopeDen: den,
      yIntercept: b,
    );
  }

  MathProblem _fn06TwoPointCoords(
    GridPoint p1,
    GridPoint p2, {
    bool showGraph = false,
    int? slopeNum,
    int? slopeDen,
    int? yIntercept,
  }) {
    final dx = p2.x - p1.x;
    final dy = p2.y - p1.y;
    final answer = reducedFraction(dy, dx);
    final twoPoints = '(${p1.x}, ${p1.y}), (${p2.x}, ${p2.y})';
    final question = showGraph
        ? '일차함수 그래프의 기울기 m을 구하세요.\n'
              '그래프에서 x의 변화량·y의 변화량을 보고, 점 $twoPoints 를 이용하세요.\n'
              '(기약분수 또는 정수)'
        : '일차함수의 그래프가 두 점 $twoPoints를 지날 때 기울기 m을 구하세요.\n'
              '(기약분수 또는 정수)';
    final signNote = dy == 0
        ? ''
        : (dy.sign == dx.sign
              ? '기울기가 양수이므로 우상향합니다.'
              : '기울기가 음수이므로 오른쪽으로 갈수록 내려갑니다.');
    return _fn06SlopeProblem(
      question: question,
      answer: answer,
      formula:
          '기울기 m = (y의 변화량)/(x의 변화량)\n'
          '= (y₂−y₁)/(x₂−x₁)',
      right:
          'x의 변화량은 ${p2.x}−(${p1.x})=$dx이고 '
          'y의 변화량은 ${p2.y}−(${p1.y})=$dy입니다. '
          '따라서 m=$dy/$dx=$answer입니다. $signNote',
      showGraph: showGraph,
      slopeNum: showGraph ? (slopeNum ?? dy) : null,
      slopeDen: showGraph ? (slopeDen ?? dx) : null,
      yIntercept: showGraph ? yIntercept : null,
      p1: showGraph ? p1 : null,
      p2: showGraph ? p2 : null,
    );
  }

  MathProblem _fn06FromEquation(Random rng) {
    final b = (1 + rng.nextInt(6)) * (rng.nextBool() ? 1 : -1);
    if (rng.nextBool()) {
      final a = (1 + rng.nextInt(5)) * (rng.nextBool() ? 1 : -1);
      final eq = 'y=${a}x${_formatB(b)}';
      return _fn06EquationSlope(
        eq,
        '$a',
        '일차함수 y=mx+b에서 x의 계수 m이 기울기입니다. 따라서 $eq의 기울기는 $a입니다.',
      );
    }
    final a = 1 + rng.nextInt(5);
    final eq = 'y=$b−${a}x';
    return _fn06EquationSlope(
      eq,
      '${-a}',
      '식을 y=${-a}x${_formatB(b)}로 정리하면 x의 계수가 ${-a}입니다. 따라서 기울기는 ${-a}입니다.',
    );
  }

  MathProblem _fn06EquationSlope(String eq, String answer, String right) {
    return _fn06SlopeProblem(
      question: '일차함수 $eq의 기울기를 구하세요.\n(기약분수 또는 정수)',
      answer: answer,
      formula: 'y=mx+b에서 x의 계수 m이 기울기이다',
      right: right,
    );
  }

  MathProblem _fn06FromDelta(Random rng) {
    final dx = 2 + rng.nextInt(5);
    var dy = (1 + rng.nextInt(8)) * (rng.nextBool() ? 1 : -1);
    if (dy == 0) dy = -2;
    final answer = reducedFraction(dy, dx);
    final yPhrase = dy > 0 ? '$dy만큼 증가' : '${-dy}만큼 감소';
    return _fn06SlopeProblem(
      question:
          'x가 $dx만큼 증가할 때 y가 $yPhrase하는 직선의 기울기를 구하세요.\n'
          '(기약분수 또는 정수)',
      answer: answer,
      formula: '기울기 m = (y의 변화량)/(x의 변화량)',
      right: 'x의 변화량은 $dx, y의 변화량은 $dy입니다. m=$dy/$dx=$answer입니다.',
    );
  }

  MathProblem _fn06Parallel(Random rng) {
    final m = (1 + rng.nextInt(5)) * (rng.nextBool() ? 1 : -1);
    final b1 = 1 + rng.nextInt(7);
    var b2 = 1 + rng.nextInt(7);
    if (b2 == b1) b2 = b1 + 2;
    final s = b2 > 0 ? '+$b2' : '$b2';
    return _fn06SlopeProblem(
      question:
          '두 일차함수 y=${m}x+$b1, y=${m}x$s의 기울기를 구하세요.\n'
          '(같은 값이면 그 수를 쓰세요. 기약분수 또는 정수)',
      answer: '$m',
      formula: 'y=mx+b에서 m이 기울기. m이 같으면 평행',
      right: '두 식 모두 x의 계수가 $m이므로 기울기는 $m입니다. y절편은 달라도 기울기가 같으므로 두 그래프는 평행합니다.',
    );
  }

  MathProblem _fn06SlopeProblem({
    required String question,
    required String answer,
    required String formula,
    required String right,
    bool showGraph = false,
    int? slopeNum,
    int? slopeDen,
    int? yIntercept,
    GridPoint? p1,
    GridPoint? p2,
  }) {
    return MathProblem(
      question: question,
      answer: answer,
      explanation: HighGeometryExplanation.build(
        formula: formula,
        steps: const [
          '두 점 또는 식을 확인한다',
          'x의 변화량(또는 x의 계수)을 본다',
          '같은 순서로 y의 변화량을 본다',
          '약분하고 부호를 확인한다',
        ],
        solutionSteps: '정답: $answer\n$right',
        tips: const ['빼는 순서를 위·아래 같게 맞춥니다.', 'm>0이면 우상향, m<0이면 우하향입니다.'],
      ),
      symbols: const ['/'],
      functionExtras: FunctionProblemExtras(
        kind: FunctionQuizKind.slopeFromGraph,
        slopeNumerator: showGraph ? slopeNum : null,
        slopeDenominator: showGraph ? slopeDen : null,
        yIntercept: showGraph ? (yIntercept ?? 0) : 0,
        hintPoint1: showGraph ? p1 : null,
        hintPoint2: showGraph ? p2 : null,
        showGraph: showGraph,
        showDeltaHints: showGraph,
        latticePoints: showGraph && p1 != null && p2 != null
            ? [p1, p2]
            : const [],
        showLatticeDots: showGraph,
        showPointCoordinates: showGraph,
      ),
    );
  }

  List<MathProblem> _generateInterceptsFromEquation(
    int count, {
    String? typeId,
  }) {
    final rng = Random(levelIdSeed('M-FN-07') ^ 0xf07);
    final types = typeId == null
        ? const [
            'y_int',
            'x_int',
            'both',
            'frac_x',
            'rearrange',
            'implicit',
            'proportional',
          ]
        : [typeId];
    final out = <MathProblem>[];
    final seen = <String>{};
    var i = 0;
    while (out.length < count && i < count * 50) {
      final t = types[i % types.length];
      i++;
      final p = _fn07Make(rng, t);
      if (p == null) continue;
      if (!seen.add(p.question)) continue;
      out.add(p);
    }
    return out;
  }

  MathProblem? _fn07Make(Random rng, String typeId) {
    switch (typeId) {
      case 'y_int':
        final m = (1 + rng.nextInt(5)) * (rng.nextBool() ? 1 : -1);
        final b = rng.nextBool()
            ? (1 + rng.nextInt(6)) * (rng.nextBool() ? 1 : -1)
            : (rng.nextBool() ? 0 : 1 + rng.nextInt(6));
        final eq = 'y=${formatLinearMx(m, 1)}${_formatB(b)}';
        return _fn07Single(
          eq: eq,
          askX: false,
          answer: '$b',
          right:
              'y절편은 y축과 만날 때의 y값입니다. y축에서는 x=0이므로 x=0을 넣으면 y=$b입니다. '
              'y=mx+b에서 상수항이 바로 y절편입니다.',
        );
      case 'x_int':
        final m = (1 + rng.nextInt(5)) * (rng.nextBool() ? 1 : -1);
        var xInt = (1 + rng.nextInt(5)) * (rng.nextBool() ? 1 : -1);
        if (rng.nextInt(6) == 0) xInt = -m; // 부호 혼동 유형
        final b = -m * xInt;
        if (b.abs() > 12) return null;
        final eq = 'y=${formatLinearMx(m, 1)}${_formatB(b)}';
        return _fn07Single(
          eq: eq,
          askX: true,
          answer: '$xInt',
          right:
              'x절편은 y=0으로 두고 구합니다. 0=${formatLinearMx(m, 1)}${_formatB(b)}이므로 x=$xInt입니다. '
              '상수항의 부호와 x절편의 부호를 혼동하지 마세요.',
        );
      case 'both':
        final m = (1 + rng.nextInt(4)) * (rng.nextBool() ? 1 : -1);
        final xInt = (1 + rng.nextInt(4)) * (rng.nextBool() ? 1 : -1);
        final b = -m * xInt;
        final eq = 'y=${formatLinearMx(m, 1)}${_formatB(b)}';
        return _fn07Dual(
          eq: eq,
          xInt: '$xInt',
          yInt: '$b',
          right:
              'y절편은 x=0을 넣으면 y=$b입니다. x절편은 y=0을 넣어 x=$xInt입니다. '
              '그래프는 ($xInt, 0)과 (0, $b)를 지납니다.',
        );
      case 'frac_x':
        final den = 2 + rng.nextInt(4);
        var num = 1 + rng.nextInt(den - 1);
        if (rng.nextBool()) num = -num;
        final mm = den;
        final bb = -num;
        final g = num.abs().gcd(den);
        final xStr = den ~/ g == 1 ? '${num ~/ g}' : '${num ~/ g}/${den ~/ g}';
        final eq = 'y=${formatLinearMx(mm, 1)}${_formatB(bb)}';
        return _fn07Single(
          eq: eq,
          askX: true,
          answer: xStr,
          right:
              'y=0으로 두면 0=${formatLinearMx(mm, 1)}${_formatB(bb)}이므로 x=$xStr입니다. '
              'x절편이 정수가 아니면 기약분수로 나타냅니다.',
        );
      case 'rearrange':
        final m = 1 + rng.nextInt(5);
        final b = (1 + rng.nextInt(6)) * (rng.nextBool() ? 1 : -1);
        final eq = 'y${_formatB(-b)}=${m}x';
        return _fn07Single(
          eq: eq,
          askX: false,
          answer: '$b',
          right:
              '식을 정리하면 y=${m}x${_formatB(b)}입니다. 상수항 $b가 y절편입니다. '
              '처음 식에 x=0을 넣어도 y${_formatB(-b)}=0, y=$b입니다.',
        );
      case 'implicit':
        final a = 1 + rng.nextInt(5);
        final d = 1 + rng.nextInt(5);
        final e = a * (1 + rng.nextInt(4));
        final eq = '${a}x+${d}y=$e';
        if (e % a != 0) return null;
        final xInt = e ~/ a;
        return _fn07Single(
          eq: eq,
          askX: true,
          answer: '$xInt',
          right:
              'x절편에서는 y=0이므로 ${a}x=$e, x=$xInt입니다. '
              'y=${-a}/$d x + ${e}/$d 로 정리하지 않아도 됩니다.',
        );
      case 'proportional':
        final m = (1 + rng.nextInt(6)) * (rng.nextBool() ? 1 : -1);
        final eq = 'y=${formatLinearMx(m, 1)}';
        return _fn07Dual(
          eq: eq,
          xInt: '0',
          yInt: '0',
          right:
              '$eq는 원점을 지나는 정비례 함수입니다. x=0이면 y=0, y=0이면 x=0이므로 두 절편 모두 0입니다.',
        );
      default:
        return null;
    }
  }

  MathProblem _fn07Single({
    required String eq,
    required bool askX,
    required String answer,
    required String right,
  }) {
    final label = askX ? 'x절편' : 'y절편';
    return MathProblem(
      question: '일차함수 $eq의 $label을 구하세요.\n(숫자 또는 기약분수)',
      answer: askX ? 'x:$answer' : 'y:$answer',
      explanation: HighGeometryExplanation.build(
        formula: askX
            ? 'x절편: y=0을 넣고 x를 구한다. 교점은 (x절편, 0)'
            : 'y절편: x=0을 넣는다. y=mx+b이면 상수항 b. 교점은 (0, y절편)',
        steps: const ['어느 축과 만나는지 본다', '그 축의 반대 좌표를 0으로 둔다', '남은 좌표를 구한다'],
        solutionSteps: '정답: $answer\n$right',
        tips: const ['절편은 점이 아니라 그 축의 좌표값입니다.', '상수항의 부호와 x절편의 부호를 혼동하지 마세요.'],
      ),
      symbols: const ['/'],
      functionExtras: FunctionProblemExtras(
        kind: FunctionQuizKind.interceptFromEquation,
        askXIntercept: askX,
        showGraph: false,
      ),
    );
  }

  MathProblem _fn07Dual({
    required String eq,
    required String xInt,
    required String yInt,
    required String right,
  }) {
    return MathProblem(
      question: '일차함수 $eq의 x절편과 y절편을 각각 구하세요.\n(x절편, y절편 순)',
      answer: 'x:$xInt,y:$yInt',
      explanation: HighGeometryExplanation.build(
        formula: 'y절편 → x=0 / x절편 → y=0',
        steps: const ['y절편: x=0', 'x절편: y=0', '교점은 (x절편, 0), (0, y절편)'],
        solutionSteps: '정답: x절편 $xInt, y절편 $yInt\n$right',
        tips: const ['정비례 y=mx는 두 절편이 모두 0입니다.'],
      ),
      symbols: const ['/', ','],
      functionExtras: FunctionProblemExtras(
        kind: FunctionQuizKind.interceptFromEquation,
        askXIntercept: true,
        showGraph: false,
      ),
    );
  }

  List<MathProblem> _generateSingleInterceptFromGraph(
    int count, {
    String? typeId,
  }) {
    final rng = Random(levelIdSeed('M-FN-08') ^ 0xf08);
    final types = typeId == null
        ? const [
            'y_int',
            'x_int',
            'both_mc',
            'value_vs_point',
            'origin',
            'scale',
          ]
        : [typeId];
    final out = <MathProblem>[];
    final seen = <String>{};
    var i = 0;
    while (out.length < count && i < count * 50) {
      final t = types[i % types.length];
      i++;
      final p = _fn08Make(rng, t);
      if (p == null) continue;
      if (!seen.add(p.question)) continue;
      out.add(p);
    }
    return out;
  }

  (int, int, int)? _fn08Line(Random rng, {required bool throughOrigin}) {
    const slopes = [
      (1, 1),
      (2, 1),
      (3, 2),
      (-2, 1),
      (-3, 2),
      (1, 2),
      (3, 1),
      (4, 3),
      (-1, 3),
      (-1, 1),
    ];
    final (num, den) = slopes[rng.nextInt(slopes.length)];
    if (num == 0) return null;
    if (throughOrigin) return (num, den, 0);
    final b = (1 + rng.nextInt(5)) * (rng.nextBool() ? 1 : -1);
    final xIntNum = -b * den;
    if (xIntNum % num != 0) return null;
    final xInt = xIntNum ~/ num;
    if (xInt == 0 || xInt.abs() > _gridMax || b.abs() > _gridMax) return null;
    return (num, den, b);
  }

  MathProblem? _fn08Make(Random rng, String typeId) {
    switch (typeId) {
      case 'y_int':
      case 'x_int':
        final line = _fn08Line(rng, throughOrigin: rng.nextInt(8) == 0);
        if (line == null) return null;
        final (num, den, b) = line;
        final xInt = b == 0 ? 0 : -b * den ~/ num;
        final askX = typeId == 'x_int';
        final value = askX ? xInt : b;
        final label = askX ? 'x절편' : 'y절편';
        return MathProblem(
          question: askX
              ? '그래프가 x축과 만나는 점의 x좌표, 즉 x절편을 구하세요.\n(그래프 이용 · 숫자만)'
              : '그래프가 y축과 만나는 점의 y좌표, 즉 y절편을 구하세요.\n(그래프 이용 · 숫자만)',
          answer: formatSingleInterceptAnswer(askX: askX, value: value),
          explanation: HighGeometryExplanation.build(
            formula: askX
                ? 'x절편 → x축과 만나는 점의 x값. 오른쪽 +, 왼쪽 −'
                : 'y절편 → y축과 만나는 점의 y값. 위 +, 아래 −',
            steps: const [
              'x절편인지 y절편인지 확인한다',
              '해당 축을 따라 직선과 만나는 점을 찾는다',
              '눈금과 부호를 읽고 값을 적는다',
            ],
            solutionSteps:
                '정답: $value\n$label은 $value입니다. 식이 없어도 축과 만나는 위치만 보면 됩니다.',
            tips: const ['절편은 점이 아니라 그 축의 좌표값입니다.', '칸 수보다 축의 눈금 숫자를 먼저 봅니다.'],
          ),
          functionExtras: FunctionProblemExtras(
            kind: FunctionQuizKind.lineInterceptSingle,
            slopeNumerator: num,
            slopeDenominator: den,
            yIntercept: b,
            xIntercept: xInt,
            askXIntercept: askX,
            showGraph: true,
          ),
        );
      case 'both_mc':
        final line = _fn08Line(rng, throughOrigin: false);
        if (line == null) return null;
        final (num, den, b) = line;
        final xInt = -b * den ~/ num;
        final correct = 'x절편 $xInt, y절편 $b';
        final options = [
          correct,
          'x절편 $b, y절편 $xInt',
          'x절편 ${-xInt}, y절편 $b',
          'x절편 ($xInt, 0), y절편 (0, $b)',
        ];
        return _fn08Mc(
          stem: '그래프의 x절편과 y절편으로 옳은 것은?',
          options: options,
          answer: 1,
          formula: 'x절편 = x축과 만나는 점의 x값, y절편 = y축과 만나는 점의 y값',
          right:
              '직선은 x축과 ($xInt, 0), y축과 (0, $b)에서 만납니다. '
              '따라서 x절편은 $xInt, y절편은 $b입니다. 교점 좌표와 절편 값을 섞지 마세요.',
          num: num,
          den: den,
          b: b,
          xInt: xInt,
        );
      case 'value_vs_point':
        final xInt = (2 + rng.nextInt(5)) * (rng.nextBool() ? 1 : -1);
        final options = [
          'x절편은 0이다.',
          'x절편은 $xInt이다.',
          'y절편은 $xInt이다.',
          'x절편은 ($xInt, 0)이다.',
        ];
        return _fn08Mc(
          stem: '그래프가 x축과 ($xInt, 0)에서 만납니다. 이에 대한 설명으로 옳은 것은?',
          options: options,
          answer: 2,
          formula: 'x절편은 x값 하나, 교점은 좌표 (x절편, 0)',
          right:
              'x절편은 x축과 만나는 점의 x좌표이므로 $xInt입니다. ($xInt, 0)은 절편의 값이 아니라 교점의 좌표입니다.',
        );
      case 'origin':
        return _fn08Mc(
          stem: '일차함수의 그래프가 원점을 지납니다. x절편과 y절편으로 옳은 것은?',
          options: const [
            'x절편 0, y절편 0',
            'x절편 1, y절편 0',
            'x절편 0, y절편 1',
            '두 절편을 알 수 없다.',
          ],
          answer: 1,
          formula: '원점 (0, 0)에서 두 축을 동시에 만남 → 두 절편 모두 0',
          right: '원점은 (0, 0)입니다. 직선이 원점에서 x축과 y축을 동시에 만나므로 x절편과 y절편이 모두 0입니다.',
          num: 2,
          den: 1,
          b: 0,
          xInt: 0,
        );
      case 'scale':
        final step = rng.nextBool() ? 2 : 5;
        final cells = 2 + rng.nextInt(3);
        final askX = rng.nextBool();
        final dirPos = rng.nextBool();
        final value = (dirPos ? 1 : -1) * step * cells;
        final dir = askX
            ? (dirPos ? '오른쪽으로' : '왼쪽으로')
            : (dirPos ? '위쪽으로' : '아래쪽으로');
        final axis = askX ? 'x축' : 'y축';
        final label = askX ? 'x절편' : 'y절편';
        return MathProblem(
          question:
              '$axis의 눈금 한 칸이 $step을 나타내는 그래프입니다. '
              '직선이 원점에서 $dir $cells칸 떨어진 위치에서 $axis과 만납니다. $label은?\n'
              '(숫자만 입력)',
          answer: formatSingleInterceptAnswer(askX: askX, value: value),
          explanation: HighGeometryExplanation.build(
            formula: '한 칸의 값 × 칸 수, 방향이 음수면 −',
            steps: const ['한 칸이 얼마인지 본다', '몇 칸인지 센다', '부호를 붙인다'],
            solutionSteps:
                '정답: $value\n한 칸이 $step이고 $cells칸이므로 ${dirPos ? '' : '음수 '}$value입니다. 칸 수만 세지 마세요.',
            tips: const ['절편을 읽기 전에 좌표축 한 칸의 값을 먼저 확인합니다.'],
          ),
          functionExtras: FunctionProblemExtras(
            kind: FunctionQuizKind.lineInterceptSingle,
            showGraph: false,
            askXIntercept: askX,
          ),
        );
      default:
        return null;
    }
  }

  MathProblem _fn08Mc({
    required String stem,
    required List<String> options,
    required int answer,
    required String formula,
    required String right,
    int? num,
    int? den,
    int? b,
    int? xInt,
  }) {
    final unique = <String>[];
    for (final o in options) {
      if (!unique.contains(o)) unique.add(o);
    }
    final correct = options[answer - 1];
    if (!unique.contains(correct)) unique.insert(0, correct);
    final four = unique.take(4).toList();
    final idx = four.indexOf(correct) + 1;
    final q = StringBuffer('$stem\n(답: 번호 1~4)');
    for (var i = 0; i < four.length; i++) {
      q.write('\n${i + 1}. ${four[i]}');
    }
    return MathProblem(
      question: q.toString(),
      answer: '$idx',
      explanation: HighGeometryExplanation.build(
        formula: formula,
        steps: const ['질문에서 x절편인지 y절편인지 본다', '축과 만나는 점을 찾는다', '값과 좌표를 구분한다'],
        solutionSteps: '정답: $idx\n$right',
        tips: const ['절편은 값 하나, 교점은 좌표 두 개입니다.'],
      ),
      functionExtras: FunctionProblemExtras(
        kind: FunctionQuizKind.lineInterceptSingle,
        slopeNumerator: num,
        slopeDenominator: den,
        yIntercept: b ?? 0,
        xIntercept: xInt,
        askXIntercept: true,
        showGraph: num != null,
      ),
    );
  }

  List<MathProblem> _generateSlopeFromIntercepts(int count, {String? typeId}) {
    final rng = Random(levelIdSeed('M-FN-10') ^ 0xf10);
    final types = typeId == null
        ? const [
            'int_pos',
            'int_neg',
            'frac_pos',
            'frac_neg',
            'reduce',
            'flip',
            'steep',
            'gentle',
            'sign',
            'direction',
            'two_point',
          ]
        : [typeId];
    final out = <MathProblem>[];
    final seen = <String>{};
    var i = 0;
    while (out.length < count && i < count * 80) {
      final t = types[i % types.length];
      i++;
      final p = _fn10Make(rng, t);
      if (p == null) continue;
      if (!seen.add(p.question)) continue;
      out.add(p);
    }
    return out;
  }

  MathProblem? _fn10Make(Random rng, String typeId) {
    final line = _fn10Pick(rng, typeId);
    if (line == null) return null;
    final a = line.a;
    final b = line.b;
    final n = line.n;
    final d = line.d;
    final slope = formatFunctionSlope(n, d);
    final isInt = d == 1;
    final useMc =
        !isInt ||
        typeId == 'frac_pos' ||
        typeId == 'frac_neg' ||
        typeId == 'reduce' ||
        typeId == 'flip' ||
        typeId == 'sign' ||
        typeId == 'gentle' ||
        typeId == 'direction';
    if (useMc && isInt) return null;
    if (!useMc && !isInt) return null;

    final sameSign = a.sign == b.sign;
    final up = n > 0;
    final mExpr = _fn10MExpr(a, b);
    final pX = GridPoint(a, 0);
    final pY = GridPoint(0, b);
    final extras = FunctionProblemExtras(
      kind: FunctionQuizKind.slopeFromIntercepts,
      slopeNumerator: n,
      slopeDenominator: d,
      yIntercept: b,
      xIntercept: a,
      hintPoint1: pX,
      hintPoint2: pY,
      latticePoints: [pX, pY],
      showLatticeDots: true,
      showPointCoordinates: true,
      showGraph: true,
    );
    final formula = 'm=−(y절편)/(x절편). x절편 a→(a, 0), y절편 b→(0, b)';
    const steps = [
      'x절편·y절편을 두 점으로 본다',
      '부호로 우상향·우하향을 예상한다',
      'm=−b/a를 계산하고 약분한다',
      '그래프 방향과 부호가 맞는지 확인한다',
    ];
    const tips = [
      'm=−b/a는 새 공식이 아니라 두 점 공식을 간단히 한 것입니다.',
      '두 절편 부호가 같으면 m<0, 다르면 m>0입니다.',
      '세로는 y절편, 가로는 x절편입니다. 분자와 분모를 뒤집지 마세요.',
    ];
    final right = _fn10Right(
      typeId: typeId,
      a: a,
      b: b,
      slope: slope,
      mExpr: mExpr,
      sameSign: sameSign,
      up: up,
    );

    if (!useMc) {
      final stem = switch (typeId) {
        'two_point' => 'x절편이 $a, y절편이 $b인 직선의 기울기를 구하세요.\n(정수)',
        _ => '그래프의 x절편이 $a, y절편이 $b일 때 직선의 기울기를 구하세요.\n(정수)',
      };
      return MathProblem(
        question: stem,
        answer: slope,
        explanation: HighGeometryExplanation.build(
          formula: formula,
          steps: steps,
          solutionSteps: '정답: $slope\n$right',
          tips: tips,
        ),
        symbols: const ['-'],
        functionExtras: extras,
      );
    }

    final options = _fn10Choices(rng, n, d);
    if (options == null) return null;
    final correctIdx = options.indexOf(slope) + 1;
    if (correctIdx < 1) return null;
    final dir = up ? '우상향' : '우하향';
    final stem = switch (typeId) {
      'direction' => '그래프는 $dir하고 x절편이 $a, y절편이 $b입니다. 이 직선의 기울기는?',
      'two_point' => 'x절편이 $a, y절편이 $b인 직선의 기울기는?',
      'sign' => 'x절편이 $a이고 y절편이 $b인 직선의 기울기는?',
      _ => '그래프의 x절편이 $a, y절편이 $b일 때 직선의 기울기는?',
    };
    final q = StringBuffer('$stem\n(답: 번호 1~4)');
    for (var i = 0; i < options.length; i++) {
      q.write('\n${i + 1}. ${options[i]}');
    }
    return MathProblem(
      question: q.toString(),
      answer: '$correctIdx',
      explanation: HighGeometryExplanation.build(
        formula: formula,
        steps: steps,
        solutionSteps: '정답: $correctIdx. $slope\n$right',
        tips: tips,
      ),
      functionExtras: extras,
    );
  }

  String _fn10MExpr(int a, int b) {
    String p(int v) => v < 0 ? '($v)' : '$v';
    return 'm=−${p(b)}/${p(a)}';
  }

  String _fn10Right({
    required String typeId,
    required int a,
    required int b,
    required String slope,
    required String mExpr,
    required bool sameSign,
    required bool up,
  }) {
    final signNote = sameSign
        ? '두 절편의 부호가 같으므로 기울기는 음수이고 그래프는 우하향입니다.'
        : '두 절편의 부호가 다르므로 기울기는 양수이고 그래프는 우상향입니다.';
    switch (typeId) {
      case 'two_point':
        return '절편 공식으로 $mExpr=$slope입니다. '
            '두 점 ($a, 0), (0, $b)를 이용하면 '
            'm=(0−${b < 0 ? '($b)' : '$b'})/($a−0)이 되어 같은 결과가 나옵니다.';
      case 'direction':
        return '$mExpr=$slope입니다. '
            '그래프가 ${up ? '우상향' : '우하향'}하므로 기울기의 부호와 방향이 일치합니다.';
      case 'sign':
        return '$signNote $mExpr=$slope입니다.';
      case 'flip':
        return '$mExpr=$slope입니다. '
            '${a.abs()}/${b.abs()}로 계산하면 x절편과 y절편의 위치를 거꾸로 사용한 것입니다. '
            '기울기는 세로 변화÷가로 변화이므로 |y절편|이 분자, |x절편|이 분모입니다.';
      case 'reduce':
        return '$mExpr를 약분하면 $slope입니다. $signNote';
      default:
        return '$mExpr=$slope입니다. $signNote';
    }
  }

  ({int a, int b, int n, int d})? _fn10Pick(Random rng, String typeId) {
    const vals = [2, 3, 4, 5, 6, -2, -3, -4, -5, -6];
    for (var attempt = 0; attempt < 80; attempt++) {
      final a = vals[rng.nextInt(vals.length)];
      final b = vals[rng.nextInt(vals.length)];
      if (a.abs() > _gridMax || b.abs() > _gridMax) continue;
      final n0 = -b;
      final d0 = a;
      final g = gcd(n0.abs(), d0.abs());
      var n = n0 ~/ g;
      var d = d0 ~/ g;
      if (d < 0) {
        n = -n;
        d = -d;
      }
      final isInt = d == 1;
      final needsReduce = g > 1 && !isInt;
      final steep = n.abs() > d;
      final gentle = n.abs() < d;
      final sameSign = a.sign == b.sign;
      final ok = switch (typeId) {
        'int_pos' || 'two_point' => isInt && n > 0,
        'int_neg' => isInt && n < 0,
        'frac_pos' => !isInt && n > 0,
        'frac_neg' => !isInt && n < 0,
        'reduce' => needsReduce,
        'flip' => !isInt && n.abs() != d,
        'steep' => steep,
        'gentle' => gentle,
        'sign' || 'direction' => !isInt,
        _ => true,
      };
      if (!ok) continue;
      if ((typeId == 'int_pos' || typeId == 'frac_pos') && sameSign) {
        continue;
      }
      if ((typeId == 'int_neg' || typeId == 'frac_neg') && !sameSign) {
        continue;
      }
      return (a: a, b: b, n: n, d: d);
    }
    return null;
  }

  List<String>? _fn10Choices(Random rng, int n, int d) {
    final correct = formatFunctionSlope(n, d);
    final seen = <String>{correct};
    final wrongs = <String>[];
    void add(int nn, int dd) {
      if (wrongs.length >= 3) return;
      if (dd == 0 || nn == 0) return;
      final eq = formatFunctionSlope(nn, dd);
      if (seen.add(eq)) wrongs.add(eq);
    }

    add(-n, d);
    add(d * n.sign, n.abs());
    add(-d * n.sign, n.abs());
    add(n + (n > 0 ? 1 : -1), d);
    add(n, d + 1);
    var guard = 0;
    while (wrongs.length < 3 && guard < 30) {
      guard++;
      add(n + rng.nextInt(5) - 2, d + rng.nextInt(3));
    }
    if (wrongs.length < 3) return null;
    final options = [correct, ...wrongs.take(3)]..shuffle(rng);
    return options;
  }

  List<MathProblem> _generateLinearFromIntercepts(int count, {String? typeId}) {
    final rng = Random(levelIdSeed('M-FN-11') ^ 0xf11);
    final types = typeId == null
        ? const [
            'both_pos',
            'both_neg',
            'int_pos',
            'int_neg',
            'unit',
            'frac_pos',
            'frac_neg',
            'reduce',
            'same_m',
            'same_b',
            'direction',
            'check',
          ]
        : [typeId];
    final out = <MathProblem>[];
    final seen = <String>{};
    var i = 0;
    while (out.length < count && i < count * 80) {
      final t = types[i % types.length];
      i++;
      final p = _fn11Make(rng, t);
      if (p == null) continue;
      if (!seen.add(p.question)) continue;
      out.add(p);
    }
    return out;
  }

  MathProblem? _fn11Make(Random rng, String typeId) {
    final line = _fn11Pick(rng, typeId);
    if (line == null) return null;
    final a = line.a;
    final b = line.b;
    final n = line.n;
    final d = line.d;
    final options = _fn11Choices(rng: rng, n: n, d: d, b: b, typeId: typeId);
    if (options == null) return null;
    final correctEq = _formatLinearEquationDisplay(n, d, b);
    final correctIdx = options.indexOf(correctEq) + 1;
    if (correctIdx < 1) return null;
    final up = n > 0;
    final dir = up ? '우상향' : '우하향';
    final stem = switch (typeId) {
      'direction' => 'x절편이 $a, y절편이 $b인 직선은 $dir합니다. 알맞은 일차함수는?',
      'check' => 'x절편이 $a, y절편이 $b인 일차함수의 식으로 옳은 것은?',
      _ => 'x절편이 $a이고 y절편이 $b인 일차함수의 식은?',
    };
    final q = StringBuffer('$stem\n(답: 번호 1~4)');
    for (var i = 0; i < options.length; i++) {
      q.write('\n${i + 1}. ${options[i]}');
    }
    final mExpr = _fn10MExpr(a, b);
    final slope = formatFunctionSlope(n, d);
    final right = _fn11Right(
      typeId: typeId,
      a: a,
      b: b,
      slope: slope,
      correctEq: correctEq,
      mExpr: mExpr,
      up: up,
    );
    final pX = GridPoint(a, 0);
    final pY = GridPoint(0, b);
    return MathProblem(
      question: q.toString(),
      answer: '$correctIdx',
      explanation: HighGeometryExplanation.build(
        formula: 'b는 y절편 그대로, m=−b/a, 식 y=mx+b',
        steps: const [
          'y절편 b를 확인한다',
          'm=−b/a로 기울기를 구한다',
          'y=mx+b에 넣는다',
          'x=0 → y=b, x=a → y=0으로 검산한다',
        ],
        solutionSteps: '정답: $correctIdx. $correctEq\n$right',
        tips: const [
          'y절편은 다시 구하지 않고 그대로 상수항으로 씁니다.',
          '두 절편 부호가 같으면 m<0, 다르면 m>0입니다.',
          '기울기만 맞고 절편이 다른 식은 정답이 아닙니다.',
        ],
      ),
      functionExtras: FunctionProblemExtras(
        kind: FunctionQuizKind.linearFromIntercepts,
        slopeNumerator: n,
        slopeDenominator: d,
        yIntercept: b,
        xIntercept: a,
        hintPoint1: pX,
        hintPoint2: pY,
        latticePoints: [pX, pY],
        showLatticeDots: true,
        showPointCoordinates: true,
        showGraph: true,
      ),
    );
  }

  String _fn11Right({
    required String typeId,
    required int a,
    required int b,
    required String slope,
    required String correctEq,
    required String mExpr,
    required bool up,
  }) {
    switch (typeId) {
      case 'same_m':
        return '기울기는 $mExpr=$slope입니다. y절편도 $b여야 하므로 $correctEq입니다.';
      case 'same_b':
        return '모든 보기의 y절편이 $b이므로 기울기만 구분합니다. $mExpr=$slope이므로 $correctEq입니다.';
      case 'direction':
        return '두 절편의 부호가 ${a.sign == b.sign ? '같으므로 기울기는 음수' : '다르므로 기울기는 양수'}입니다. '
            '그래프가 ${up ? '우상향' : '우하향'}하므로 x계수의 부호가 맞아야 합니다. '
            '$mExpr=$slope, b=$b이므로 $correctEq입니다.';
      case 'check':
        return '$mExpr=$slope이고 b=$b이므로 $correctEq입니다. '
            '검산하면 x=0일 때 y=$b이고, x=$a일 때 y=0이 되어 두 절편을 모두 만족합니다.';
      case 'unit':
        return 'b=$b이고 $mExpr=$slope입니다. '
            '기울기가 1이면 1x 대신 x, −1이면 −x로 쓰므로 $correctEq입니다.';
      case 'reduce':
        return 'y절편은 $b이므로 b=$b입니다. $mExpr를 약분하면 $slope입니다. 따라서 $correctEq입니다.';
      default:
        return 'y절편이 $b이므로 b=$b입니다. $mExpr=$slope이므로 $correctEq입니다.';
    }
  }

  ({int a, int b, int n, int d})? _fn11Pick(Random rng, String typeId) {
    const vals = [2, 3, 4, 5, 6, -2, -3, -4, -5, -6];
    for (var attempt = 0; attempt < 80; attempt++) {
      final a = vals[rng.nextInt(vals.length)];
      final b = vals[rng.nextInt(vals.length)];
      if (a.abs() > _gridMax || b.abs() > _gridMax) continue;
      final n0 = -b;
      final d0 = a;
      final g = gcd(n0.abs(), d0.abs());
      var n = n0 ~/ g;
      var d = d0 ~/ g;
      if (d < 0) {
        n = -n;
        d = -d;
      }
      final isInt = d == 1;
      final needsReduce = g > 1 && !isInt;
      final ok = switch (typeId) {
        'both_pos' => a > 0 && b > 0,
        'both_neg' => a < 0 && b < 0,
        'int_pos' => isInt && n > 0,
        'int_neg' => isInt && n < 0,
        'unit' => isInt && n.abs() == 1,
        'frac_pos' => !isInt && n > 0,
        'frac_neg' => !isInt && n < 0,
        'reduce' => needsReduce,
        'same_m' || 'same_b' => true,
        'direction' => !isInt,
        'check' => isInt,
        _ => true,
      };
      if (!ok) continue;
      return (a: a, b: b, n: n, d: d);
    }
    return null;
  }

  List<String>? _fn11Choices({
    required Random rng,
    required int n,
    required int d,
    required int b,
    required String typeId,
  }) {
    final correct = _formatLinearEquationDisplay(n, d, b);
    final seen = <String>{correct};
    final wrongs = <String>[];
    void add(int nn, int dd, int bb) {
      if (wrongs.length >= 3) return;
      if (dd == 0 || nn == 0) return;
      final eq = _formatLinearEquationDisplay(nn, dd, bb);
      if (seen.add(eq)) wrongs.add(eq);
    }

    if (typeId == 'same_m') {
      for (final db in [-b, b + 2, b - 2, b + 4, -b + 2, 2 * b]) {
        if (db == b) continue;
        add(n, d, db);
      }
    } else if (typeId == 'same_b') {
      add(-n, d, b);
      if (d != 1) add(d * n.sign, n.abs(), b);
      add(n + 1, d, b);
      add(n - 1, d, b);
      add(2 * n, d, b);
    } else {
      add(-n, d, b);
      add(n, d, -b);
      if (d != 1) add(d * n.sign, n.abs(), b);
      add(-n, d, -b);
      add(n + 1, d, b);
    }
    var guard = 0;
    while (wrongs.length < 3 && guard < 40) {
      guard++;
      if (typeId == 'same_m') {
        add(n, d, b + rng.nextInt(9) - 4);
      } else if (typeId == 'same_b') {
        add(n + rng.nextInt(7) - 3, d, b);
      } else {
        add(n + rng.nextInt(5) - 2, d, b + rng.nextInt(7) - 3);
      }
    }
    if (wrongs.length < 3) return null;
    final options = [correct, ...wrongs.take(3)]..shuffle(rng);
    return options;
  }

  List<MathProblem> _generateLinearFromTwoPoints(int count, {String? typeId}) {
    final rng = Random(levelIdSeed('M-FN-09') ^ 0xf09);
    final types = typeId == null
        ? const [
            'pos',
            'neg',
            'frac_pos',
            'frac_neg',
            'y_axis',
            'origin',
            'neg_coord',
            'check',
            'graph',
          ]
        : [typeId];
    final out = <MathProblem>[];
    final seen = <String>{};
    var i = 0;
    while (out.length < count && i < count * 80) {
      final t = types[i % types.length];
      i++;
      final p = _fn09Make(rng, t);
      if (p == null) continue;
      if (!seen.add(p.question)) continue;
      out.add(p);
    }
    return out;
  }

  MathProblem? _fn09Make(Random rng, String typeId) {
    final line = _fn09Pick(rng, typeId);
    if (line == null) return null;
    final x1 = line.x1;
    final y1 = line.y1;
    final x2 = line.x2;
    final y2 = line.y2;
    final n = line.n;
    final d = line.d;
    final b = line.b;
    final options = _fn09Choices(rng: rng, n: n, d: d, b: b, typeId: typeId);
    if (options == null) return null;
    final correctEq = _formatLinearEquationDisplay(n, d, b);
    final correctIdx = options.indexOf(correctEq) + 1;
    if (correctIdx < 1) return null;

    final stem = switch (typeId) {
      'graph' => '그래프의 두 점을 지나는 일차함수의 식은?',
      'check' => '두 점 ($x1, $y1), ($x2, $y2)을 모두 지나는 직선은?',
      _ => '두 점 ($x1, $y1), ($x2, $y2)을 지나는 일차함수의 식은?',
    };
    final q = StringBuffer('$stem\n(답: 번호 1~4)');
    for (var i = 0; i < options.length; i++) {
      q.write('\n${i + 1}. ${options[i]}');
    }

    final mText = formatFunctionSlope(n, d);
    final mx = formatLinearMx(n, d);
    final right = _fn09Right(
      typeId: typeId,
      x1: x1,
      y1: y1,
      x2: x2,
      y2: y2,
      mText: mText,
      mx: mx,
      b: b,
      correctEq: correctEq,
      correctIdx: correctIdx,
    );
    final p1 = GridPoint(x1, y1);
    final p2 = GridPoint(x2, y2);
    return MathProblem(
      question: q.toString(),
      answer: '$correctIdx',
      explanation: HighGeometryExplanation.build(
        formula: 'm=(y의 변화량)/(x의 변화량), 그다음 y=mx+b에 한 점을 넣어 b',
        steps: const [
          '두 점의 좌표를 확인한다',
          '기울기 m을 구한다',
          'y=mx+b에 한 점을 넣어 b를 구한다',
          '다른 점으로 검산한다',
        ],
        solutionSteps: '정답: $correctIdx. $correctEq\n$right',
        tips: const [
          '직선의 방향을 정하는 m을 먼저 찾고, 위치를 정하는 b는 나중에 찾습니다.',
          '어느 점을 넣어도 같은 b가 나옵니다.',
          '객관식에서는 기울기가 다른 보기를 먼저 지울 수 있습니다.',
        ],
      ),
      functionExtras: FunctionProblemExtras(
        kind: FunctionQuizKind.linearFromTwoPoints,
        slopeNumerator: n,
        slopeDenominator: d,
        yIntercept: b,
        graphPoint1: p1,
        graphPoint2: p2,
        hintPoint1: p1,
        hintPoint2: p2,
        latticePoints: [p1, p2],
        showLatticeDots: true,
        showPointCoordinates: true,
        showGraph: true,
      ),
    );
  }

  String _fn09Right({
    required String typeId,
    required int x1,
    required int y1,
    required int x2,
    required int y2,
    required String mText,
    required String mx,
    required int b,
    required String correctEq,
    required int correctIdx,
  }) {
    final bPart = _formatB(b);
    String p(int v) => v < 0 ? '($v)' : '$v';
    final mExpr = 'm=(${p(y2)}−${p(y1)})/(${p(x2)}−${p(x1)})';
    switch (typeId) {
      case 'y_axis':
        return '(0, $b)는 y축 위의 점이므로 y절편이 바로 $b입니다. '
            '기울기는 $mExpr=$mText이므로 $correctEq입니다.';
      case 'origin':
        return '원점을 지나므로 b=0입니다. '
            '기울기는 $mExpr=$mText이므로 $correctEq입니다.';
      case 'same_m':
        return '모든 보기의 기울기가 $mText이므로 절편만 구분합니다. '
            '점 ($x1, $y1)을 y=$mx+b에 넣으면 b=$b입니다. '
            '따라서 $correctEq입니다.';
      case 'same_b':
        return 'y절편이 모두 $b이므로 기울기만 비교합니다. '
            '$mExpr=$mText이므로 $correctEq입니다.';
      case 'check':
        return '$correctIdx번 $correctEq에 ($x1, $y1)을 넣으면 성립하고, '
            '($x2, $y2)을 넣어도 성립합니다. 두 점을 모두 만족하므로 정답입니다.';
      case 'graph':
        return '그래프에서 읽은 두 점은 ($x1, $y1), ($x2, $y2)입니다. '
            '$mExpr=$mText이고, 한 점을 넣으면 b=$b이므로 $correctEq입니다.';
      default:
        return '기울기는 $mExpr=$mText입니다. '
            '식을 y=$mx$bPart로 놓고 점 ($x1, $y1)을 넣으면 b=$b입니다. '
            '따라서 $correctEq입니다.';
    }
  }

  ({int x1, int y1, int x2, int y2, int n, int d, int b})? _fn09Pick(
    Random rng,
    String typeId,
  ) {
    for (var attempt = 0; attempt < 60; attempt++) {
      late int n;
      late int d;
      late int b;
      switch (typeId) {
        case 'pos':
          n = 1 + rng.nextInt(4);
          d = 1;
          b = rng.nextInt(3) == 0
              ? (1 + rng.nextInt(5))
              : -(1 + rng.nextInt(12));
          break;
        case 'neg':
          n = -(1 + rng.nextInt(4));
          d = 1;
          b = (1 + rng.nextInt(8)) * (rng.nextBool() ? 1 : -1);
          break;
        case 'frac_pos':
        case 'frac_neg':
          const fracs = [(1, 2), (1, 3), (2, 3), (3, 2), (3, 4), (1, 4)];
          final f = fracs[rng.nextInt(fracs.length)];
          n = (typeId == 'frac_neg' ? -1 : 1) * f.$1;
          d = f.$2;
          b = rng.nextInt(4) == 0
              ? 0
              : (1 + rng.nextInt(4)) * (rng.nextBool() ? 1 : -1);
          break;
        case 'y_axis':
          n = (1 + rng.nextInt(4)) * (rng.nextBool() ? 1 : -1);
          d = 1;
          b = (1 + rng.nextInt(5)) * (rng.nextBool() ? 1 : -1);
          break;
        case 'origin':
          const fracs = [(1, 1), (2, 1), (3, 1), (1, 2), (3, 2), (2, 3)];
          final f = fracs[rng.nextInt(fracs.length)];
          n = (rng.nextBool() ? 1 : -1) * f.$1;
          d = f.$2;
          b = 0;
          break;
        case 'neg_coord':
          n = (1 + rng.nextInt(3)) * (rng.nextBool() ? 1 : -1);
          d = 1;
          b = 1 + rng.nextInt(6);
          break;
        case 'same_b':
          n = (1 + rng.nextInt(4)) * (rng.nextBool() ? 1 : -1);
          d = 1;
          b = (2 + rng.nextInt(5)) * (rng.nextBool() ? 1 : -1);
          break;
        default:
          n = (1 + rng.nextInt(4)) * (rng.nextBool() ? 1 : -1);
          d = rng.nextInt(4) == 0 ? 2 : 1;
          if (d == 2 && n.abs().isEven) {
            n = n.isNegative ? -1 : 1;
          }
          b = rng.nextInt(9) - 4;
      }

      final pts = <GridPoint>[];
      for (var x = -_gridMax; x <= _gridMax; x++) {
        final yNum = n * x + b * d;
        if (yNum % d != 0) continue;
        final y = yNum ~/ d;
        if (y.abs() > _gridMax) continue;
        pts.add(GridPoint(x, y));
      }
      if (pts.length < 2) continue;

      late GridPoint p1;
      late GridPoint p2;
      if (typeId == 'y_axis' || typeId == 'origin') {
        final axisPts = pts.where((p) => p.x == 0).toList();
        if (axisPts.isEmpty) continue;
        p1 = axisPts.first;
        final others = pts.where((p) => p.x != 0).toList();
        if (others.isEmpty) continue;
        p2 = others[rng.nextInt(others.length)];
      } else if (typeId == 'neg_coord') {
        final pairs = <(GridPoint, GridPoint)>[];
        for (var i = 0; i < pts.length; i++) {
          for (var j = i + 1; j < pts.length; j++) {
            final a = pts[i];
            final c = pts[j];
            if (a.x == c.x) continue;
            if (a.x < 0 || a.y < 0 || c.x < 0 || c.y < 0) {
              pairs.add((a, c));
            }
          }
        }
        if (pairs.isEmpty) continue;
        final pair = pairs[rng.nextInt(pairs.length)];
        p1 = pair.$1;
        p2 = pair.$2;
      } else {
        final pairs = <(GridPoint, GridPoint)>[];
        for (var i = 0; i < pts.length; i++) {
          for (var j = i + 1; j < pts.length; j++) {
            final dx = (pts[j].x - pts[i].x).abs();
            if (dx == 0 || dx > 5) continue;
            pairs.add((pts[i], pts[j]));
          }
        }
        if (pairs.isEmpty) continue;
        final pair = pairs[rng.nextInt(pairs.length)];
        p1 = pair.$1;
        p2 = pair.$2;
      }
      if (p1.x == p2.x) continue;
      if (p1.x > p2.x) {
        final tmp = p1;
        p1 = p2;
        p2 = tmp;
      }
      final g = n.abs().gcd(d.abs());
      n = n ~/ g;
      d = d ~/ g;
      if (d < 0) {
        n = -n;
        d = -d;
      }
      if ((typeId == 'frac_pos' || typeId == 'frac_neg') && d == 1) continue;
      if (typeId == 'frac_pos' && n <= 0) continue;
      if (typeId == 'frac_neg' && n >= 0) continue;
      return (x1: p1.x, y1: p1.y, x2: p2.x, y2: p2.y, n: n, d: d, b: b);
    }
    return null;
  }

  List<String>? _fn09Choices({
    required Random rng,
    required int n,
    required int d,
    required int b,
    required String typeId,
  }) {
    final correct = _formatLinearEquationDisplay(n, d, b);
    final seen = <String>{correct};
    final wrongs = <String>[];

    void add(int nn, int dd, int bb) {
      if (wrongs.length >= 3) return;
      if (dd == 0 || nn == 0) return;
      final g = nn.abs().gcd(dd.abs());
      var a = nn ~/ g;
      var c = dd ~/ g;
      if (c < 0) {
        a = -a;
        c = -c;
      }
      final eq = _formatLinearEquationDisplay(a, c, bb);
      if (seen.add(eq)) wrongs.add(eq);
    }

    if (typeId == 'same_m') {
      for (final db in [1, -1, 2, -2, 3, -3, 4, -4, 5, -5]) {
        add(n, d, b + db);
      }
    } else if (typeId == 'same_b') {
      for (final dn in [1, -1, 2, -2, 3, -3, -n, n + 1]) {
        add(n + dn, d, b);
      }
      add(-n, d, b);
    } else {
      add(n, d, b + 1);
      add(n, d, b - 1);
      add(n + 1, d, b);
      add(n - 1, d, b);
      add(-n, d, b);
      if (d != 1) add(d * n.sign, n.abs(), b);
      add(n + 1, d, b + 1);
      add(n, d, b + n);
    }

    var guard = 0;
    while (wrongs.length < 3 && guard < 50) {
      guard++;
      if (typeId == 'same_m') {
        add(n, d, b + rng.nextInt(11) - 5);
      } else if (typeId == 'same_b') {
        add(n + rng.nextInt(7) - 3, d, b);
      } else {
        add(n + rng.nextInt(5) - 2, d, b + rng.nextInt(7) - 3);
      }
    }
    if (wrongs.length < 3) return null;
    final options = [correct, ...wrongs.take(3)]..shuffle(rng);
    return options;
  }

  String _formatLinearEquationDisplay(int num, int den, int b) =>
      'y=${formatLinearMx(num, den)}${_formatB(b)}';

  String _formatB(int b) {
    if (b == 0) return '';
    return b > 0 ? '+$b' : '$b';
  }

  List<MathProblem> _generateQuadraticIdentify(int count) {
    final rng = Random(levelIdSeed('M-FN-12'));
    final pool = <_FunctionTypeScenario>[];
    for (final equation in quadraticIdentifyCatalog()) {
      final reading = readQuadraticIdentifyExpression(equation);
      if (reading == null) {
        throw StateError('이차함수 보기를 판별하지 못했습니다: $equation');
      }
      pool.add(
        _FunctionTypeScenario(
          equation,
          reading.isQuadratic ? '이차함수' : '이차함수가 아님',
          reading.isQuadratic,
          reading.note,
        ),
      );
    }
    final quadsPlain = pool
        .where((s) => s.isQuadratic && !_quadraticLooksWorked(s.equation))
        .toList();
    final quadsWorked = pool
        .where((s) => s.isQuadratic && _quadraticLooksWorked(s.equation))
        .toList();
    final decoys = pool.where(_quadraticDecoy).toList();
    final cubics = pool
        .where((s) => !s.isQuadratic && s.equation.contains('³'))
        .toList();
    final rationals = pool
        .where(
          (s) =>
              !s.isQuadratic &&
              s.equation.contains('/') &&
              !s.equation.contains('³'),
        )
        .toList();
    final plains = pool.where((s) {
      if (s.isQuadratic) return false;
      final eq = s.equation;
      return !eq.contains('²') &&
          !eq.contains('³') &&
          !eq.contains('/') &&
          !eq.contains('(');
    }).toList();
    if (quadsPlain.isEmpty ||
        quadsWorked.isEmpty ||
        decoys.length < 4 ||
        cubics.isEmpty ||
        rationals.isEmpty ||
        plains.length < 4) {
      throw StateError(
        '이차함수 보기 풀이 부족합니다. '
        'plain=${quadsPlain.length} worked=${quadsWorked.length} '
        'decoy=${decoys.length} cubic=${cubics.length} '
        'rational=${rationals.length} plainOther=${plains.length}',
      );
    }

    final used = <String, int>{};
    final out = <MathProblem>[];
    final seen = <String>{};
    var index = 0;
    var guard = 0;
    while (out.length < count && guard < count * 80) {
      guard++;
      final round = index;
      index++;
      final askForQuadratic = round.isEven;
      final correct = askForQuadratic
          ? _pickQuadraticScenario(
              rng,
              (round ~/ 2) % 3 == 0 ? quadsPlain : quadsWorked,
              used,
            )
          : _pickQuadraticScenario(rng, switch ((round ~/ 2) % 4) {
              0 => decoys,
              1 => cubics,
              2 => rationals,
              _ => plains,
            }, used);
      if (correct == null) continue;
      final wrongPools = askForQuadratic
          ? [decoys, (round ~/ 2).isEven ? cubics : rationals, plains]
          : [
              quadsWorked,
              quadsPlain,
              (round ~/ 2).isEven ? quadsWorked : quadsPlain,
            ];
      final wrongs = <_FunctionTypeScenario>[];
      final chosen = <String>{correct.equation};
      final simplified = <String>{
        readQuadraticIdentifyExpression(correct.equation)?.simplified ?? '',
      };
      var wrongGuard = 0;
      while (wrongs.length < 3 && wrongGuard < 40) {
        wrongGuard++;
        final source = wrongPools[wrongs.length];
        final pick = _pickQuadraticScenario(rng, source, used, cap: 4);
        if (pick == null || chosen.contains(pick.equation)) continue;
        if (pick.isQuadratic == correct.isQuadratic) continue;
        final simple =
            readQuadraticIdentifyExpression(pick.equation)?.simplified ??
            pick.equation;
        if (simplified.contains(simple)) continue;
        chosen.add(pick.equation);
        simplified.add(simple);
        wrongs.add(pick);
      }
      if (wrongs.length < 3) continue;

      final options = [correct, ...wrongs]..shuffle(rng);
      final answer =
          options.indexWhere((o) => o.equation == correct.equation) + 1;
      if (answer <= 0) continue;
      final signature = [
        askForQuadratic ? 'q' : 'n',
        ...options.map((o) => o.equation),
      ].join('|');
      if (!seen.add(signature)) continue;

      for (final option in options) {
        used[option.equation] = (used[option.equation] ?? 0) + 1;
      }
      final stem = StringBuffer(
        askForQuadratic ? '다음 중 이차함수인 식을 고르세요.\n' : '다음 중 이차함수가 아닌 식을 고르세요.\n',
      );
      for (var i = 0; i < options.length; i++) {
        stem.writeln('${i + 1}. ${options[i].equation}');
      }
      out.add(
        MathProblem(
          question: stem.toString().trim(),
          answer: '$answer',
          explanation: DualPaneText.encode(
            '【적용공식】\n'
                '정리한 식 y=ax²+bx+c, a≠0\n'
                '최고차 2\n\n'
                '정답: $answer\n한 줄: 전개한 뒤 x²항이 남는지 본다',
            '정답: ${correct.equation}\n${correct.note}',
          ),
          functionExtras: const FunctionProblemExtras(
            kind: FunctionQuizKind.quadraticIdentify,
          ),
        ),
      );
    }
    for (final extra in _fn12ConceptBank()) {
      if (out.length >= count) break;
      out.add(extra);
    }
    return out;
  }

  bool _quadraticLooksWorked(String equation) =>
      equation.contains('(') || equation.contains('/');

  bool _quadraticDecoy(_FunctionTypeScenario scenario) {
    if (scenario.isQuadratic) return false;
    final eq = scenario.equation;
    return (eq.contains('²') || eq.contains('(')) &&
        !eq.contains('³') &&
        !eq.contains('/');
  }

  _FunctionTypeScenario? _pickQuadraticScenario(
    Random rng,
    List<_FunctionTypeScenario> pool,
    Map<String, int> used, {
    int cap = 3,
  }) {
    if (pool.isEmpty) return null;
    final fresh = [
      for (final item in pool)
        if ((used[item.equation] ?? 0) < cap) item,
    ];
    final source = fresh.isNotEmpty ? fresh : pool;
    var best = 1 << 30;
    for (final item in source) {
      final n = used[item.equation] ?? 0;
      if (n < best) best = n;
    }
    final ties = [
      for (final item in source)
        if ((used[item.equation] ?? 0) == best) item,
    ];
    return ties[rng.nextInt(ties.length)];
  }

  List<MathProblem> _fn12ConceptBank() => [
    _quadraticMc(
      question: 'x²-4x+3=0에 대한 설명으로 옳은 것은?',
      answer: 2,
      options: const ['이차함수', '이차방정식', '일차함수', '이차식만 있고 방정식은 아니다'],
      summary:
          '【적용공식】\n'
          '식 / 방정식(=0) / 함수(y=)\n\n'
          '정답: 2\n한 줄: 등호 오른쪽이 0이면 방정식',
      explanation: '등호 오른쪽이 0이고 x를 찾는 식이므로 이차방정식입니다. y=가 없어 이차함수가 아닙니다.',
      extras: const FunctionProblemExtras(
        kind: FunctionQuizKind.quadraticIdentify,
      ),
    ),
    _quadraticMc(
      question: 'y=ax²+3x-2가 이차함수가 되기 위한 a의 조건은?',
      answer: 1,
      options: const ['a≠0', 'a=0', 'a>0', 'a=1'],
      summary:
          '【적용공식】\n'
          'a≠0 이어야 x²항이 남는다\n\n'
          '정답: 1\n한 줄: a=0이면 일차식',
      explanation: 'a=0이면 x²항이 사라져 y=3x-2가 되므로 이차함수가 아닙니다.',
      extras: const FunctionProblemExtras(
        kind: FunctionQuizKind.quadraticIdentify,
      ),
    ),
    _quadraticMc(
      question: 'y=5/x가 이차함수가 아닌 가장 직접적인 이유는?',
      answer: 3,
      options: const ['상수항이 없어서', '그래프가 원점을 지나서', 'x가 분모에 있어서', '계수가 5라서'],
      summary:
          '【적용공식】\n'
          '최종 형태 y=ax²+bx+c, a≠0\n\n'
          '정답: 3\n한 줄: 분모의 x는 이차함수 꼴이 아니다',
      explanation: 'x가 분모에 있어 정리해도 y=ax²+bx+c 꼴이 되지 않습니다.',
      extras: const FunctionProblemExtras(
        kind: FunctionQuizKind.quadraticIdentify,
      ),
    ),
  ];

  List<MathProblem> _generateQuadraticACompare(int count) {
    final rng = Random(levelIdSeed('M-FN-13'));
    final out = <MathProblem>[];
    final seen = <String>{};
    void addUnique(MathProblem p) {
      if (out.length >= count) return;
      if (seen.add(p.question)) out.add(p);
    }

    const packs = [
      [(1, 3), (-1, 2), (1, 1), (-2, 1)],
      [(2, 1), (-1, 1), (1, 2), (-1, 4)],
      [(3, 1), (-1, 3), (1, 1), (-2, 1)],
      [(1, 2), (-3, 1), (2, 1), (-1, 1)],
      [(4, 1), (-1, 2), (1, 4), (-1, 1)],
      [(1, 1), (-4, 1), (1, 5), (-1, 2)],
    ];
    final criteria = [
      '가장 a값이 큰',
      '가장 a값이 작은',
      'y축에 가장 가까운',
      'x축에 가장 가까운',
      '아래로 볼록이면서 가장 좁은',
      '위로 볼록이면서 가장 넓은',
    ];
    var round = 0;
    var graphGuard = 0;
    final graphTarget = count < 8 ? count : (count ~/ 2).clamp(8, 24);
    while (out.length < graphTarget &&
        out.length < count &&
        graphGuard < count * 40) {
      graphGuard++;
      final picked = List<(int, int)>.from(packs[rng.nextInt(packs.length)])
        ..shuffle(rng);
      final parabolas = [
        for (var i = 0; i < picked.length; i++)
          ParabolaDescriptor(
            index: i + 1,
            aNumerator: picked[i].$1,
            aDenominator: picked[i].$2,
          ),
      ];
      final aVals = [for (final p in parabolas) p.aNumerator / p.aDenominator];
      if (aVals.toSet().length != 4) continue;
      if (!aVals.any((a) => a > 0) || !aVals.any((a) => a < 0)) continue;
      final criterion = criteria[round++ % criteria.length];
      final target = _fn13CompareTarget(parabolas, criterion);
      final sig =
          '$criterion|${parabolas.map((p) => '${p.index}:${p.aNumerator}/${p.aDenominator}').join(',')}';
      if (!seen.add(sig)) continue;
      final stem = StringBuffer('좌표평면의 ①~④ 그래프 중 $criterion 그래프를 고르세요.\n');
      for (var i = 1; i <= 4; i++) {
        stem.writeln('$i. 그래프 ${'①②③④'[i - 1]}');
      }
      out.add(
        MathProblem(
          question: stem.toString().trim(),
          answer: '$target',
          explanation: DualPaneText.encode(
            '【적용공식】\n'
                'a 부호 → 방향\n'
                '|a| 큼 → 좁음(y축에 가까움)\n\n'
                '정답: $target\n한 줄: a의 대소와 |a|의 대소를 구분',
            'y=ax²에서 |a|가 클수록 y축에 가깝고, |a|가 작을수록 넓습니다. a=2와 a=−5면 2가 더 크지만 |−5|가 더 커서 −5쪽이 좁습니다.',
          ),
          functionExtras: FunctionProblemExtras(
            kind: FunctionQuizKind.quadraticACompare,
            parabolas: parabolas,
          ),
        ),
      );
    }
    for (final extra in _fn13ConceptBank()) {
      addUnique(extra);
    }
    var extraI = 0;
    while (out.length < count && extraI < count * 20) {
      switch (extraI % 6) {
        case 0:
          addUnique(_fn13ConvexMc(rng));
        case 1:
          addUnique(_fn13NarrowMc(rng));
        case 2:
          addUnique(_fn13WideMc(rng));
        case 3:
          addUnique(_fn13VertexAxisMc(rng));
        case 4:
          addUnique(_fn13CompareTwoMc(rng));
        default:
          addUnique(_fn13PointOnMc(rng));
      }
      extraI++;
    }
    return out;
  }

  int _fn13CompareTarget(List<ParabolaDescriptor> parabolas, String criterion) {
    double aOf(ParabolaDescriptor p) => p.aNumerator / p.aDenominator;
    if (criterion == '가장 a값이 큰') {
      return _indexOfMax(parabolas, aOf);
    }
    if (criterion == '가장 a값이 작은') {
      return _indexOfMin(parabolas, aOf);
    }
    if (criterion == 'y축에 가장 가까운') {
      return _indexOfMax(parabolas, (p) => aOf(p).abs());
    }
    if (criterion == 'x축에 가장 가까운') {
      return _indexOfMin(parabolas, (p) => aOf(p).abs());
    }
    if (criterion == '아래로 볼록이면서 가장 좁은') {
      return _indexOfMax(parabolas, (p) => aOf(p) > 0 ? aOf(p) : -999);
    }
    return _indexOfMin(parabolas, (p) => aOf(p) < 0 ? aOf(p).abs() : 999);
  }

  List<MathProblem> _fn13ConceptBank() => [
    _quadraticMc(
      question: 'y=-3x²의 그래프 모양으로 옳은 것은?',
      answer: 2,
      options: const ['아래로 볼록한 ∪', '위로 볼록한 ∩', '직선', '그래프를 알 수 없다'],
      summary:
          '【적용공식】\n'
          'a>0 ∪, a<0 ∩\n\n'
          '정답: 2\n한 줄: 부호만 보면 방향',
      explanation: 'a=-3<0이므로 위로 볼록한 ∩ 모양입니다.',
      extras: const FunctionProblemExtras(
        kind: FunctionQuizKind.quadraticIdentify,
        showGraph: false,
      ),
    ),
    _quadraticMc(
      question: '다음 중 가장 좁은 포물선은?',
      answer: 4,
      options: const ['y=(1/2)x²', 'y=x²', 'y=2x²', 'y=-5x²'],
      summary:
          '【적용공식】\n'
          '폭은 |a|\n\n'
          '정답: 4\n한 줄: 음수여도 |a|가 크면 좁다',
      explanation:
          '폭은 |a|가 클수록 좁습니다. 보기의 |a|는 1/2, 1, 2, 5이므로 y=-5x²가 가장 좁습니다.',
      extras: const FunctionProblemExtras(
        kind: FunctionQuizKind.quadraticIdentify,
        showGraph: false,
      ),
    ),
    _quadraticMc(
      question: 'y=(1/3)x²의 꼭짓점과 축은?',
      answer: 1,
      options: const [
        '꼭짓점 (0,0), 축 x=0',
        '꼭짓점 (0,3), 축 x=0',
        '꼭짓점 (0,1/3), 축 x=0',
        '꼭짓점 (0,0), 축 y=0',
      ],
      summary:
          '【적용공식】\n'
          'y=ax² → 꼭짓점 (0,0), 축 x=0\n\n'
          '정답: 1\n한 줄: a와 관계없이 원점',
      explanation: '기본형 y=ax²는 a와 관계없이 꼭짓점 (0,0), 축 x=0입니다.',
      extras: const FunctionProblemExtras(
        kind: FunctionQuizKind.quadraticIdentify,
        showGraph: false,
      ),
    ),
    _quadraticMc(
      question: 'y=ax²에서 |a|가 클수록 그래프는?',
      answer: 2,
      options: const ['더 넓어진다', '더 좁아진다(y축에 가까워진다)', '꼭짓점이 올라간다', '축이 움직인다'],
      summary:
          '【적용공식】\n'
          '|a| 큼 → 좁음\n\n'
          '정답: 2',
      explanation: '|a|가 클수록 같은 x에서 |y|가 커서 y축에 가깝고 좁은 포물선이 됩니다.',
      extras: const FunctionProblemExtras(
        kind: FunctionQuizKind.quadraticIdentify,
        showGraph: false,
      ),
    ),
  ];

  String _fn13Ax2(int a) {
    final coef = switch (a) {
      1 => '',
      -1 => '-',
      _ => '$a',
    };
    return 'y=${coef}x²';
  }

  MathProblem _fn13ConvexMc(Random rng) {
    final a = [-5, -4, -3, -2, -1, 1, 2, 3, 4, 5][rng.nextInt(10)];
    final cup = a > 0;
    return _quadraticMc(
      question: '${_fn13Ax2(a)}의 그래프 모양으로 옳은 것은?',
      answer: cup ? 1 : 2,
      options: const ['아래로 볼록한 ∪', '위로 볼록한 ∩', '직선', '그래프를 알 수 없다'],
      summary:
          '【적용공식】\n'
          'a>0 ∪, a<0 ∩\n\n'
          '정답: ${cup ? 1 : 2}',
      explanation: 'a=$a이므로 ${cup ? '아래로 볼록한 ∪' : '위로 볼록한 ∩'}입니다.',
      extras: const FunctionProblemExtras(
        kind: FunctionQuizKind.quadraticIdentify,
        showGraph: false,
      ),
    );
  }

  MathProblem _fn13NarrowMc(Random rng) {
    final absVals = [1, 2, 3, 4, 5]..shuffle(rng);
    final used = absVals.take(4).toList();
    final signs = [1, -1, 1, -1]..shuffle(rng);
    final as = [for (var i = 0; i < 4; i++) signs[i] * used[i]];
    final best = as.reduce((a, b) => a.abs() >= b.abs() ? a : b);
    final opts = [for (final a in as) _fn13Ax2(a)];
    return _quadraticMc(
      question: '다음 중 가장 좁은 포물선은?',
      answer: as.indexOf(best) + 1,
      options: opts,
      summary:
          '【적용공식】\n'
          '폭은 |a|\n\n'
          '정답: ${as.indexOf(best) + 1}',
      explanation: '폭은 |a|가 클수록 좁습니다. 보기 중 |a|가 가장 큰 ${_fn13Ax2(best)}입니다.',
      extras: const FunctionProblemExtras(
        kind: FunctionQuizKind.quadraticIdentify,
        showGraph: false,
      ),
    );
  }

  MathProblem _fn13WideMc(Random rng) {
    final absVals = [1, 2, 3, 4, 5]..shuffle(rng);
    final used = absVals.take(4).toList();
    final signs = [1, -1, 1, -1]..shuffle(rng);
    final as = [for (var i = 0; i < 4; i++) signs[i] * used[i]];
    final best = as.reduce((a, b) => a.abs() <= b.abs() ? a : b);
    final opts = [for (final a in as) _fn13Ax2(a)];
    return _quadraticMc(
      question: '다음 중 가장 넓은 포물선은?',
      answer: as.indexOf(best) + 1,
      options: opts,
      summary:
          '【적용공식】\n'
          '폭은 |a| (작을수록 넓음)\n\n'
          '정답: ${as.indexOf(best) + 1}',
      explanation: '|a|가 작을수록 넓습니다. 보기 중 |a|가 가장 작은 ${_fn13Ax2(best)}입니다.',
      extras: const FunctionProblemExtras(
        kind: FunctionQuizKind.quadraticIdentify,
        showGraph: false,
      ),
    );
  }

  MathProblem _fn13VertexAxisMc(Random rng) {
    final a = [-4, -3, -2, -1, 2, 3, 4, 5][rng.nextInt(8)];
    return _quadraticMc(
      question: '${_fn13Ax2(a)}의 꼭짓점과 축은?',
      answer: 1,
      options: [
        '꼭짓점 (0,0), 축 x=0',
        '꼭짓점 ($a,0), 축 x=$a',
        '꼭짓점 (0,$a), 축 x=0',
        '꼭짓점 (0,0), 축 y=0',
      ],
      summary:
          '【적용공식】\n'
          'y=ax² → 꼭짓점 (0,0), 축 x=0\n\n'
          '정답: 1',
      explanation: '기본형 y=ax²는 a=$a여도 꼭짓점 (0,0), 축 x=0입니다.',
      extras: const FunctionProblemExtras(
        kind: FunctionQuizKind.quadraticIdentify,
        showGraph: false,
      ),
    );
  }

  MathProblem _fn13CompareTwoMc(Random rng) {
    final pair = [
      (2, 1),
      (3, 1),
      (4, 1),
      (5, 2),
      (3, 2),
      (-5, -1),
      (-4, 1),
      (4, -2),
    ][rng.nextInt(8)];
    final a = pair.$1;
    final b = pair.$2;
    final narrow = a.abs() >= b.abs() ? a : b;
    final wide = a.abs() >= b.abs() ? b : a;
    final askNarrow = rng.nextBool();
    return _quadraticMc(
      question: askNarrow
          ? '${_fn13Ax2(a)}와 ${_fn13Ax2(b)} 중 더 좁은 그래프는?'
          : '${_fn13Ax2(a)}와 ${_fn13Ax2(b)} 중 더 넓은 그래프는?',
      answer: 1,
      options: [
        _fn13Ax2(askNarrow ? narrow : wide),
        _fn13Ax2(askNarrow ? wide : narrow),
        '같다',
        'a의 부호에 따라 다르다',
      ],
      summary:
          '【적용공식】\n'
          '폭은 |a|\n\n'
          '정답: 1',
      explanation:
          '|a|는 ${a.abs()}, ${b.abs()}이므로 ${askNarrow ? '더 좁은' : '더 넓은'} 쪽은 ${_fn13Ax2(askNarrow ? narrow : wide)}입니다.',
      extras: const FunctionProblemExtras(
        kind: FunctionQuizKind.quadraticIdentify,
        showGraph: false,
      ),
    );
  }

  MathProblem _fn13PointOnMc(Random rng) {
    final a = [-3, -2, -1, 1, 2, 3][rng.nextInt(6)];
    final x = [1, 2, 3, -1, -2][rng.nextInt(5)];
    final y = a * x * x;
    final off = y + (a > 0 ? 1 : -1) * (x.abs() + 1);
    final swapped = x == y ? '($y,${x + 1})' : '($y,$x)';
    return _quadraticMc(
      question: '${_fn13Ax2(a)}의 그래프 위에 있는 점은?',
      answer: 1,
      options: ['($x,$y)', '($x,$off)', '(${x + 1},$y)', swapped],
      summary:
          '【적용공식】\n'
          'y=ax²에 대입\n\n'
          '정답: 1',
      explanation: 'x=$x이면 y=$a×${x * x}=$y이므로 ($x,$y)가 그래프 위에 있습니다.',
      extras: const FunctionProblemExtras(
        kind: FunctionQuizKind.quadraticIdentify,
        showGraph: false,
      ),
    );
  }

  List<MathProblem> _generateQuadraticAFromPoint(int count) {
    final rng = Random(levelIdSeed('M-FN-14'));
    final out = <MathProblem>[];
    final seen = <String>{};
    void add(MathProblem p) {
      if (out.length >= count) return;
      if (seen.add(p.question)) out.add(p);
    }

    var graphGuard = 0;
    while (out.length < 5 && out.length < count && graphGuard < 80) {
      graphGuard++;
      add(_fn14DirMc(rng, showPoint: true));
    }
    var i = 0;
    while (out.length < count && i < count * 40) {
      switch (i % 5) {
        case 0:
          add(_fn14DirMc(rng, showPoint: false));
        case 1:
          add(_fn14IntegerKey(rng));
        case 2:
          add(_fn14FracMc(rng));
        case 3:
          add(_fn14OriginMc());
        default:
          add(_fn14SymMc(rng));
      }
      i++;
    }
    return out;
  }

  MathProblem _fn14DirMc(Random rng, {required bool showPoint}) {
    var x = rng.nextInt(4) + 1;
    if (rng.nextBool()) x = -x;
    final a = [1, 2, 3, -1, -2][rng.nextInt(5)];
    final y = a * x * x;
    final correct = 'a=$a, ${a > 0 ? '아래로 볼록' : '위로 볼록'}';
    final wrongs = <String>{
      'a=${-a}, ${a > 0 ? '위로 볼록' : '아래로 볼록'}',
      'a=${a + (a > 0 ? 1 : -1)}, ${a > 0 ? '아래로 볼록' : '위로 볼록'}',
      'a=$a, ${a > 0 ? '위로 볼록' : '아래로 볼록'}',
    }.toList();
    final options = [correct, ...wrongs];
    return _quadraticMc(
      question: 'y=ax²가 점 ($x, $y)을 지납니다. a와 볼록 방향은?',
      answer: 1,
      options: options,
      summary:
          '【적용공식】\n'
          'a=q/p², p≠0\n'
          'a의 부호 = q의 부호\n\n'
          '정답: 1\n한 줄: 음수 x도 먼저 제곱',
      explanation:
          '$y=a×($x)²=${x * x}a 이므로 a=$a입니다. '
          'a가 ${a > 0 ? '양수이므로 아래로 볼록' : '음수이므로 위로 볼록'}합니다.',
      extras: FunctionProblemExtras(
        kind: FunctionQuizKind.quadraticAFromPoint,
        graphPoint1: showPoint ? GridPoint(x, y) : null,
        showPointCoordinates: showPoint,
        showGraph: showPoint,
      ),
    );
  }

  MathProblem _fn14IntegerKey(Random rng) {
    var x = rng.nextInt(4) + 2;
    if (rng.nextBool()) x = -x;
    final a = [1, 2, 3, -1, -2, -3][rng.nextInt(6)];
    final y = a * x * x;
    return MathProblem(
      question: 'y=ax²가 점 ($x,$y)을 지날 때 a를 구하세요.\n(정수)',
      answer: '$a',
      explanation: DualPaneText.encode(
        '【적용공식】\n'
            'a=q/p²\n\n'
            '정답 $a\n한 줄: ($x)²=${x * x} 먼저',
        '$y=a×($x)²=${x * x}a이므로 a=$a입니다.',
      ),
      symbols: const ['-'],
      functionExtras: const FunctionProblemExtras(
        kind: FunctionQuizKind.quadraticAFromPoint,
        showGraph: false,
      ),
    );
  }

  MathProblem _fn14FracMc(Random rng) {
    final x = [2, 4][rng.nextInt(2)];
    const aNum = 1;
    const aDen = 2;
    final y = aNum * x * x ~/ aDen;
    return _quadraticMc(
      question: 'y=ax²가 점 ($x,$y)을 지날 때 a는?',
      answer: 2,
      options: const ['2', '1/2', '-1/2', '8'],
      summary:
          '【적용공식】\n'
          'a=q/p² 기약분수\n\n'
          '정답: 2\n한 줄: 정수로 어림하지 않는다',
      explanation: '$y=${x * x}a이므로 a=1/2입니다.',
      extras: const FunctionProblemExtras(
        kind: FunctionQuizKind.quadraticAFromPoint,
        showGraph: false,
      ),
    );
  }

  MathProblem _fn14OriginMc() => _quadraticMc(
    question: 'y=ax²가 (0,0)을 지난다는 정보만으로 a를 구할 수 있나요?',
    answer: 2,
    options: const ['구할 수 있다', '구할 수 없다', 'a=0이다', 'a=1이다'],
    summary:
        '【적용공식】\n'
        '0=a×0 은 모든 a에서 성립\n\n'
        '정답: 2\n한 줄: x≠0인 점이 필요하다',
    explanation: '0=a×0은 모든 a에서 성립하므로 a를 하나로 정할 수 없습니다.',
    extras: const FunctionProblemExtras(
      kind: FunctionQuizKind.quadraticAFromPoint,
      showGraph: false,
    ),
  );

  MathProblem _fn14SymMc(Random rng) {
    final x = rng.nextInt(3) + 2;
    final a = rng.nextInt(3) + 1;
    final y = a * x * x;
    return _quadraticMc(
      question: 'y=${a}x²가 점 ($x,$y)를 지납니다. 반드시 함께 지나는 점은?',
      answer: 4,
      options: ['($x,${-y})', '(${-x},${-y})', '($y,$x)', '(${-x},$y)'],
      summary:
          '【적용공식】\n'
          '(p,q)를 지나면 (−p,q)도 지난다\n\n'
          '정답: 4\n한 줄: x의 부호만 바꿔도 x²은 같다',
      explanation: 'x의 부호만 바꿔도 x²은 같으므로 (${-x},$y)를 지납니다.',
      extras: const FunctionProblemExtras(
        kind: FunctionQuizKind.quadraticAFromPoint,
        showGraph: false,
      ),
    );
  }

  List<MathProblem> _generateQuadraticGraphChoice(int count) {
    final rng = Random(levelIdSeed('M-FN-15'));
    final out = <MathProblem>[];
    while (out.length < count) {
      final a = [1, -1, 2, -2, 3, -3, 4, -4][rng.nextInt(8)];
      final b = [-5, -4, -3, -2, -1, 1, 2, 3, 4, 5][rng.nextInt(10)];
      final correct = ParabolaDescriptor(
        index: 1,
        aNumerator: a,
        aDenominator: 1,
        b: b,
      );
      final candidates = <ParabolaDescriptor>[
        correct,
        ParabolaDescriptor(index: 2, aNumerator: -a, aDenominator: 1, b: b),
        ParabolaDescriptor(index: 3, aNumerator: a, aDenominator: 1, b: -b),
        ParabolaDescriptor(
          index: 4,
          aNumerator: a.abs() == 1 ? a * 2 : a ~/ 2,
          aDenominator: 1,
          b: b,
        ),
      ]..shuffle(rng);
      final parabolas = [
        for (var i = 0; i < candidates.length; i++)
          ParabolaDescriptor(
            index: i + 1,
            aNumerator: candidates[i].aNumerator,
            aDenominator: candidates[i].aDenominator,
            b: candidates[i].b,
          ),
      ];
      final answer =
          parabolas.indexWhere((p) => p.aNumerator == a && p.b == b) + 1;
      final stem = StringBuffer(
        '이차함수 y=${_formatQuadraticEquation(a, b)}의 그래프를 고르세요.\n',
      );
      for (var i = 1; i <= 4; i++) {
        stem.writeln('$i. 그래프 ${'①②③④'[i - 1]}');
      }
      out.add(
        MathProblem(
          question: stem.toString().trim(),
          answer: '$answer',
          explanation:
              'y=ax²+bx에서 a=$a, b=$b입니다.\n'
              'a의 부호는 볼록 방향, b는 원점에서의 접선 기울기와 대칭축 위치를 결정합니다.',
          functionExtras: FunctionProblemExtras(
            kind: FunctionQuizKind.quadraticGraphChoice,
            parabolas: parabolas,
          ),
        ),
      );
    }
    return out;
  }

  MathProblem _quadraticMc({
    required String question,
    required int answer,
    required List<String> options,
    required String explanation,
    String? summary,
    FunctionProblemExtras? extras,
  }) {
    // 중복 보기 제거 (방어 코드)
    final uniqueOptions = <String>[];
    for (final opt in options) {
      if (!uniqueOptions.contains(opt)) {
        uniqueOptions.add(opt);
      }
    }

    // 정답이 여전히 리스트에 있는지 확인 후 재정렬
    String correctText = options[answer - 1];
    if (!uniqueOptions.contains(correctText)) {
      // 드물지만 정답이 중복 제거로 사라진 경우 (이론상 발생 어려움)
      uniqueOptions.insert(0, correctText);
    }

    // 정답 위치 재계산 (최대 4개로 제한)
    final finalOptions = uniqueOptions.take(4).toList();
    final newAnswer = finalOptions.indexOf(correctText) + 1;

    final stem = StringBuffer()..writeln(question);
    for (var i = 0; i < finalOptions.length; i++) {
      stem.writeln('${i + 1}. ${finalOptions[i]}');
    }

    final dualExplanation = summary == null
        ? explanation
        : DualPaneText.encode(summary, explanation);

    return MathProblem(
      question: stem.toString().trim(),
      answer: '$newAnswer',
      explanation: dualExplanation,
      functionExtras: extras,
    );
  }

  List<MathProblem> _cycleQuadratic(
    int count,
    String seed,
    List<MathProblem> pool,
  ) {
    final rng = Random(levelIdSeed(seed));
    final shuffled = List<MathProblem>.from(pool)..shuffle(rng);
    return [for (var i = 0; i < count; i++) shuffled[i % shuffled.length]];
  }

  List<MathProblem> _generateQuadraticVerticalShift(int count) {
    final rng = Random(levelIdSeed('M-FN-16'));
    const aValues = [-3, -2, -1, 1, 2, 3];
    const cValues = [-6, -5, -4, -3, -2, 2, 3, 4, 5, 6];
    final out = <MathProblem>[];
    final seen = <String>{};
    var index = 0;

    while (out.length < count && index < count * 20) {
      final a = aValues[index % aValues.length];
      final c = cValues[(index ~/ aValues.length) % cValues.length];
      final type = index % 5;
      index++;

      final problem = switch (type) {
        0 => _quadraticVerticalShiftVertexProblem(a, c),
        1 => _quadraticVerticalShiftMoveProblem(a, c),
        2 => _quadraticVerticalShiftSymmetryProblem(a, c),
        3 => _quadraticVerticalShiftCompareProblem(a, c),
        _ => _quadraticVerticalShiftPointProblem(a, c, rng),
      };
      if (seen.add(problem.question)) out.add(problem);
    }

    return out;
  }

  MathProblem _quadraticVerticalShiftVertexProblem(int a, int c) {
    final equation = _formatAx2C(a, c);
    final wrongC = -c;
    return _quadraticMc(
      question: '이차함수 $equation의 꼭짓점과 y절편으로 알맞은 것은?',
      answer: 1,
      options: [
        '꼭짓점 (0,$c), y절편 $c',
        '꼭짓점 ($c,0), y절편 0',
        '꼭짓점 (0,$wrongC), y절편 $c',
        '꼭짓점 ($a,$c), y절편 $a',
      ],
      summary:
          '【적용공식】\n'
          'y=ax²+q → 꼭짓점 (0,q)\n'
          'y절편 = q\n\n'
          '정답: 1\n한 줄: q가 상하 위치',
      explanation:
          'y=ax²+q는 y=ax²을 위아래로 q만큼 평행이동한 그래프입니다. q=$c이므로 꼭짓점은 (0,$c), y절편도 $c입니다.',
      extras: _quadraticRefExtras(a: a, c: c, showVertex: true),
    );
  }

  MathProblem _quadraticVerticalShiftMoveProblem(int a, int c) {
    final equation = _formatAx2C(a, c);
    final base = _formatAx2C(a, 0);
    final direction = c > 0 ? '위쪽' : '아래쪽';
    final opposite = c > 0 ? '아래쪽' : '위쪽';
    return _quadraticMc(
      question: '$equation은 $base을 어떻게 평행이동한 그래프인가요?',
      answer: 1,
      options: [
        '$direction ${c.abs()}',
        '$opposite ${c.abs()}',
        '오른쪽 ${c.abs()}',
        '왼쪽 ${c.abs()}',
      ],
      explanation: '상수항 c=$c이므로 그래프 전체가 $direction으로 ${c.abs()}만큼 이동합니다.',
      extras: _quadraticRefExtras(a: a, c: c, showVertex: true),
    );
  }

  MathProblem _quadraticVerticalShiftSymmetryProblem(int a, int c) {
    final equation = _formatAx2C(a, c);
    final reflectedBase = _formatAx2C(-a, 0);
    final direction = c > 0 ? '위쪽' : '아래쪽';
    return _quadraticMc(
      question:
          '$equation을 만들기 위해 ${_formatAx2C(a.abs(), 0)}에 먼저 적용할 대칭이동과 이동은?',
      answer: a < 0 ? 1 : 2,
      options: [
        'x축 대칭 후 $direction ${c.abs()}',
        '대칭이동 없이 $direction ${c.abs()}',
        'y축 대칭 후 $direction ${c.abs()}',
        '원점 대칭 후 오른쪽 ${c.abs()}',
      ],
      explanation: a < 0
          ? 'a가 음수이면 ${_formatAx2C(a.abs(), 0)}을 x축 대칭이동해 $reflectedBase로 만든 뒤 $direction ${c.abs()}만큼 이동합니다.'
          : 'a가 양수이면 x축 대칭이동 없이 위아래로만 이동합니다. y축 대칭은 y=ax²의 모양을 바꾸지 않습니다.',
      extras: _quadraticRefExtras(a: a, c: c, showVertex: true),
    );
  }

  MathProblem _quadraticVerticalShiftCompareProblem(int a, int c) {
    final equation = _formatAx2C(a, c);
    final direction = c > 0 ? '위' : '아래';
    return _quadraticMc(
      question: '$equation의 그래프에 대한 설명으로 옳은 것은?',
      answer: 2,
      options: [
        '대칭축은 x=$c이다',
        '대칭축은 y축이고 꼭짓점은 (0,$c)이다',
        '꼭짓점은 ($c,0)이고 y절편은 0이다',
        '그래프는 y=$c에 대해 좌우 대칭이다',
      ],
      explanation:
          'y=ax²+c는 y축에 대해 대칭이고 꼭짓점은 (0,c)입니다. 여기서는 (0,$c)이며, y=ax²보다 $direction쪽에 있습니다.',
      extras: _quadraticRefExtras(a: a, c: c, showVertex: true),
    );
  }

  MathProblem _quadraticVerticalShiftPointProblem(int a, int c, Random rng) {
    final x = rng.nextInt(3) + 1;
    final sign = rng.nextBool() ? 1 : -1;
    final px = x * sign;
    final y = a * px * px + c;
    final equation = _formatAx2C(a, c);
    final distractors = <String>{
      '${a * px + c}',
      '${a * px * px - c}',
      '${-y}',
      '${y + a}',
      '${y - 1}',
      '${c}',
    }..remove('$y');
    final options = <String>['$y', ...distractors.take(3)];
    return _quadraticMc(
      question: '$equation의 그래프 위에서 x=$px일 때 y값은?',
      answer: 1,
      options: options,
      explanation: 'x=$px를 대입하면 y=$a×($px)²${_formatSignedConstant(c)}=$y입니다.',
      extras: _quadraticRefExtras(
        a: a,
        c: c,
        showVertex: true,
        point: GridPoint(px, y),
      ),
    );
  }

  List<MathProblem> _generateQuadraticHorizontalShift(int count) {
    final rng = Random(levelIdSeed('M-FN-17'));
    const aValues = [-3, -2, -1, 1, 2, 3];
    const pValues = [-6, -5, -4, -3, -2, 2, 3, 4, 5, 6];
    final out = <MathProblem>[];
    final seen = <String>{};
    var index = 0;

    while (out.length < count && index < count * 20) {
      final a = aValues[index % aValues.length];
      final p = pValues[(index ~/ aValues.length) % pValues.length];
      final type = index % 5;
      index++;

      final problem = switch (type) {
        0 => _quadraticHorizontalVertexProblem(a, p),
        1 => _quadraticHorizontalMoveProblem(a, p),
        2 => _quadraticHorizontalOverlapProblem(a, p, rng),
        3 => _quadraticHorizontalSymmetryProblem(a, p),
        _ => _quadraticHorizontalPointProblem(a, p, rng),
      };
      if (seen.add(problem.question)) out.add(problem);
    }

    return out;
  }

  MathProblem _quadraticHorizontalVertexProblem(int a, int p) {
    final equation = _formatAParenXP2(a, p);
    return _quadraticMc(
      question: '이차함수 $equation의 축과 꼭짓점은?',
      answer: 1,
      options: [
        '축 x=$p, 꼭짓점 ($p,0)',
        '축 x=${-p}, 꼭짓점 (${-p},0)',
        '축 x=0, 꼭짓점 ($p,0)',
        '축 x=$p, 꼭짓점 (0,$p)',
      ],
      summary:
          '【적용공식】\n'
          'x-p=0 → x=p\n'
          '꼭짓점 (p,0), 축 x=p\n\n'
          '정답: 1\n한 줄: 괄호가 0인 곳이 꼭짓점',
      explanation: 'y=a(x-p)²의 축은 x=p, 꼭짓점은 (p,0)입니다. 여기서는 p=$p입니다.',
      extras: _quadraticVertexExtras(a: a, p: p, q: 0, showVertex: true),
    );
  }

  MathProblem _quadraticHorizontalMoveProblem(int a, int p) {
    final equation = _formatAParenXP2(a, p);
    final base = _formatAx2C(a, 0);
    final direction = p > 0 ? '오른쪽' : '왼쪽';
    final opposite = p > 0 ? '왼쪽' : '오른쪽';
    return _quadraticMc(
      question: '$equation은 $base을 어떻게 평행이동한 그래프인가요?',
      answer: 2,
      options: [
        '$opposite ${p.abs()}',
        '$direction ${p.abs()}',
        '위쪽 ${p.abs()}',
        '아래쪽 ${p.abs()}',
      ],
      explanation: 'x-p 꼴에서 p=$p이므로 y=ax²을 $direction으로 ${p.abs()}만큼 이동합니다.',
      extras: _quadraticVertexExtras(a: a, p: p, q: 0, showVertex: true),
    );
  }

  MathProblem _quadraticHorizontalOverlapProblem(int a, int p, Random rng) {
    var q = p;
    while (q == p) {
      q = rng.nextInt(11) - 5;
      if (q == 0) q = 6;
    }
    final from = _formatAParenXP2(a, p);
    final to = _formatAParenXP2(a, q);
    final move = q - p;
    final direction = move > 0 ? '오른쪽' : '왼쪽';
    final opposite = move > 0 ? '왼쪽' : '오른쪽';
    return _quadraticMc(
      question: '$from의 그래프를 x축 방향으로 어떻게 평행이동하면 $to와 겹치나요?',
      answer: 1,
      options: [
        '$direction ${move.abs()}',
        '$opposite ${move.abs()}',
        '위쪽 ${move.abs()}',
        '아래쪽 ${move.abs()}',
      ],
      explanation:
          '꼭짓점의 x좌표가 $p에서 $q로 바뀌어야 합니다. 따라서 x축 방향으로 $direction ${move.abs()}만큼 이동하면 겹칩니다.',
      // 이동 "전" 그래프를 참고로 표시
      extras: _quadraticVertexExtras(a: a, p: p, q: 0, showVertex: true),
    );
  }

  MathProblem _quadraticHorizontalSymmetryProblem(int a, int p) {
    final equation = _formatAParenXP2(a, p);
    return _quadraticMc(
      question: '$equation의 그래프에 대한 설명으로 옳은 것은?',
      answer: 3,
      options: [
        'y축에 대해 대칭이고 꼭짓점은 (0,$p)',
        'x축에 대해 대칭이고 꼭짓점은 ($p,0)',
        '직선 x=$p에 대해 대칭이고 꼭짓점은 ($p,0)',
        '직선 y=$p에 대해 대칭이고 꼭짓점은 (0,$p)',
      ],
      explanation: 'y=a(x-p)²의 대칭축은 직선 x=p입니다. 여기서는 x=$p입니다.',
      extras: _quadraticVertexExtras(a: a, p: p, q: 0, showVertex: true),
    );
  }

  MathProblem _quadraticHorizontalPointProblem(int a, int p, Random rng) {
    final dx = rng.nextInt(3) + 1;
    final x = p + (rng.nextBool() ? dx : -dx);
    final y = a * (x - p) * (x - p);
    final equation = _formatAParenXP2(a, p);
    final distractors = <String>{
      '${a * x * x}',
      '${a * (x + p) * (x + p)}',
      '${-y}',
      '${y + 1}',
      '${a * dx}',
      '0',
    }..remove('$y');
    final options = <String>['$y', ...distractors.take(3)];
    return _quadraticMc(
      question: '$equation의 그래프 위에서 x=$x일 때 y값은?',
      answer: 1,
      options: options,
      explanation: 'x=$x를 대입하면 y=$a×($x-$p)²=$y입니다.',
      extras: _quadraticVertexExtras(
        a: a,
        p: p,
        q: 0,
        showVertex: true,
        point: GridPoint(x, y),
      ),
    );
  }

  List<MathProblem> _generateQuadraticVertexForm(int count) {
    final out = <MathProblem>[];
    final seen = <String>{};
    var index = 0;
    while (out.length < count && index < count * 20) {
      final a = const [-2, -1, 1, 2][index % 4];
      final p = const [-3, -2, -1, 1, 2, 3][(index ~/ 4) % 6];
      final q = const [-5, -2, 0, 3, 5][(index ~/ 24) % 5];
      final problem = switch (index % 3) {
        0 => _quadraticVertexAxisProblem(a, p, q),
        1 => _quadraticVertexMaxMinProblem(a, p, q),
        _ => _fn18PointA(a, p, q),
      };
      index++;
      if (seen.add(problem.question)) out.add(problem);
    }
    return out;
  }

  MathProblem _fn18PointA(int a, int p, int q) {
    final r = p + 2;
    final s = a * 4 + q;
    final inner = p >= 0 ? '(x-$p)²' : '(x+${-p})²';
    final qPart = q == 0 ? '' : (q > 0 ? '+$q' : '$q');
    return MathProblem(
      question:
          '꼭짓점이 ($p,$q)이고 점 ($r,$s)을 지나는 y=a$inner$qPart에서 a를 구하세요.\n(정수)',
      answer: '$a',
      explanation: DualPaneText.encode(
        '【적용공식】\n'
            '꼭짓점으로 p,q → 한 점으로 a\n'
            's=a(r-p)²+q\n\n'
            '정답 $a',
        '$s=a($r-$p)²+$q=4a+$q이므로 a=$a입니다.',
      ),
      symbols: const ['-'],
      functionExtras: const FunctionProblemExtras(
        kind: FunctionQuizKind.quadraticIdentify,
        showGraph: false,
      ),
    );
  }

  MathProblem _quadraticVertexAxisProblem(int a, int p, int q) {
    final equation = _formatVertexEquation(a, p, q);
    final open = a > 0 ? '아래로 볼록 ∪' : '위로 볼록 ∩';
    return _quadraticMc(
      question: '$equation의 꼭짓점과 축은?',
      answer: 1,
      options: [
        '꼭짓점 ($p,$q), 축 x=$p',
        '꼭짓점 (${-p},$q), 축 x=${-p}',
        '꼭짓점 ($p,${-q}), 축 x=$p',
        '꼭짓점 ($q,$p), 축 x=$q',
      ],
      summary:
          'y=a(x−p)²+q\n'
          '꼭짓점 ($p, $q)\n'
          '축 x=$p\n'
          'a=$a → $open',
      explanation:
          '이 식은 꼭짓점형이에요.\n\n'
          '① 괄호 (x−p)에서 p=$p → 꼭짓점의 x\n'
          '② 맨 끝 +q 에서 q=$q → 꼭짓점의 y\n'
          '③ 따라서 꼭짓점 ($p, $q), 축은 세로선 x=$p\n\n'
          '함정 보기처럼 p 부호를 뒤집거나\n'
          'x·y를 바꾸지 않도록 주의하세요.\n\n'
          '그래프 탭의 빨간 점(꼭짓점)과 맞춰 보세요!',
      extras: _quadraticVertexExtras(a: a, p: p, q: q, showVertex: true),
    );
  }

  MathProblem _quadraticVertexMaxMinProblem(int a, int p, int q) {
    final equation = _formatVertexEquation(a, p, q);
    final askMax = a < 0;
    final extLabel = askMax ? '최댓값' : '최솟값';
    // 보기 중복 방지 (q=0 이면 ±q 동일, p=q 이면 축·극값 혼동 보기 겹침)
    final distractors = <String>{
      '$p',
      '${-q}',
      '${q + a.abs()}',
      '${q - a.abs()}',
      '${p + q}',
      askMax ? '없음' : '${-p}',
    }..remove('$q');
    final options = <String>['$q', ...distractors.take(3)];
    return _quadraticMc(
      question: '$equation의 $extLabel은?',
      answer: 1,
      options: options,
      summary:
          'a=$a → ${askMax ? '위로 볼록 ∩' : '아래로 볼록 ∪'}\n'
          '꼭짓점 y = q = $q\n'
          '$extLabel = $q',
      explanation:
          '꼭짓점은 포물선의 ${askMax ? '꼭대기' : '바닥'}입니다.\n\n'
          '· a=${a} 이므로 ${askMax ? '위로 볼록(∩) → 최댓값만 존재' : '아래로 볼록(∪) → 최솟값만 존재'}\n'
          '· 그 높이가 꼭짓점의 y좌표 q=$q\n'
          '· 따라서 $extLabel은 $q\n\n'
          'x좌표 p=$p 는 “언제” 극값인지이고,\n'
          '묻는 값이 최댓값/최솟값이면 y인 q를 고르세요.\n\n'
          '그래프에서 꼭짓점 높이를 확인해 보세요!',
      extras: _quadraticVertexExtras(a: a, p: p, q: q, showVertex: true),
    );
  }

  List<MathProblem> _generateQuadraticAxis(int count) {
    final out = <MathProblem>[];
    final seen = <String>{};
    var index = 0;
    while (out.length < count && index < count * 20) {
      final a = const [1, 2, 3, -1, -2][index % 5];
      final p = const [-4, -3, -2, -1, 1, 2, 3, 4][(index ~/ 5) % 8];
      final q = const [-3, -1, 0, 2][(index ~/ 40) % 4];
      final b = -2 * a * p;
      final c = a * p * p + q;
      final axisOpts = <String>{
        'x=$p',
        'x=${-p}',
        'x=$b',
        'x=$c',
        'x=${p + 1}',
        'x=${a}',
      };
      // 정답을 맨 앞에 두고 나머지 3개
      final axisList = <String>[
        'x=$p',
        ...axisOpts.where((e) => e != 'x=$p').take(3),
      ];
      final eq = _formatStandardQuadratic(a, b, c);
      final problem = switch (index % 4) {
        0 => _quadraticMc(
          question: '$eq의 축은?',
          answer: 1,
          options: axisList,
          summary:
              '【적용공식】\n'
              '축 x=−b/(2a)\n'
              '완전제곱에서 나온 결과\n\n'
              '정답: 1\n한 줄: a와 b를 함께 본다',
          explanation:
              '일반형 y=ax²+bx+c의 축은 x=-b/(2a)입니다.\n'
              '−b/(2a)=${_minusText(-b)}÷(2×${_parenNeg(a)})=${_minusText(p)} → 축 x=${_minusText(p)}. 완전제곱으로 바꿔도 같습니다.',
          // 정답(축) 노출 방지: 참고 그래프를 숨긴다.
          extras: const FunctionProblemExtras(
            kind: FunctionQuizKind.quadraticIdentify,
            showGraph: false,
          ),
        ),
        1 => MathProblem(
          question: '$eq의 축을 구하세요.\n(정수, x= 없이 숫자만)',
          answer: '$p',
          explanation: DualPaneText.encode(
            '【적용공식】\n축 x=−b/(2a)\n\n정답 $p',
            'a=${_minusText(a)}, b=${_minusText(b)}이므로 x=−b/(2a)=${_minusText(-b)}÷(2×${_parenNeg(a)})=${_minusText(p)}입니다.',
          ),
          symbols: const ['-'],
          // 정답(축) 노출 방지: 참고 그래프를 숨긴다.
          functionExtras: const FunctionProblemExtras(
            kind: FunctionQuizKind.quadraticIdentify,
            showGraph: false,
          ),
        ),
        2 => MathProblem(
          question:
              'y=${a == 1
                  ? ''
                  : a == -1
                  ? '-'
                  : a}x²+bx-3의 축이 x=$p일 때 b를 구하세요.\n(정수)',
          answer: '${-2 * a * p}',
          explanation: DualPaneText.encode(
            '【적용공식】\n−b/(2a)=p → b=−2ap\n\n정답 ${-2 * a * p}',
            '축 x=${_minusText(p)}이므로 −b÷(2×${_parenNeg(a)})=${_minusText(p)}, b=${_minusText(-2 * a * p)}입니다.',
          ),
          symbols: const ['-'],
          functionExtras: const FunctionProblemExtras(
            kind: FunctionQuizKind.quadraticIdentify,
            showGraph: false,
          ),
        ),
        _ => _quadraticMc(
          question:
              '${_formatStandardQuadratic(a, b, 1)}과 ${_formatStandardQuadratic(a, b, 20)}의 축에 대한 설명으로 옳은 것은?',
          answer: 1,
          options: [
            '두 축 모두 x=$p',
            'c가 큰 함수의 축이 오른쪽',
            '축을 비교할 수 없다',
            '첫째만 x=$p',
          ],
          summary:
              '【적용공식】\n'
              '축은 a와 b, c는 위아래만\n\n'
              '정답: 1',
          explanation:
              '두 식은 a=$a, b=$b가 같으므로 축은 둘 다 x=$p입니다. c가 달라도 축은 변하지 않습니다.',
        ),
      };
      index++;
      if (seen.add(problem.question)) out.add(problem);
    }
    return out;
  }

  List<MathProblem> _generateQuadraticVertexFromStandard(int count) {
    final out = <MathProblem>[];
    final seen = <String>{};
    var index = 0;
    while (out.length < count && index < count * 20) {
      final a = const [1, 2, -1, -2][index % 4];
      final p = const [-3, -2, -1, 1, 2, 3][(index ~/ 4) % 6];
      final q = const [-5, -2, 1, 4][(index ~/ 28) % 4];
      final b = -2 * a * p;
      final c = a * p * p + q;
      final vertexOpts = <String>{
        '($p,$q)',
        '(${-p},$q)',
        '($p,${-q})',
        '($b,$c)',
        '($q,$p)',
        '($p,${q + a})',
      };
      final vertexList = <String>[
        '($p,$q)',
        ...vertexOpts.where((e) => e != '($p,$q)').take(3),
      ];
      final problem = _quadraticMc(
        question: '${_formatStandardQuadratic(a, b, c)}의 꼭짓점은?',
        answer: 1,
        options: vertexList,
        summary:
            '【적용공식】\n'
            'p=−b/(2a) → q=f(p)\n\n'
            '정답: 1\n한 줄: 축 구한 뒤 대입',
        explanation:
            '축 x=−b/(2a)=${_minusText(p)}이고, x=${_minusText(p)}를 대입하면 y=${_minusText(q)}이므로 꼭짓점은 (${_minusText(p)}, ${_minusText(q)})입니다. 완전제곱으로 바꿔도 같은 점입니다.',
        // 정답(꼭짓점) 노출 방지: 참고 그래프를 숨긴다.
        extras: const FunctionProblemExtras(
          kind: FunctionQuizKind.quadraticIdentify,
          showGraph: false,
        ),
      );
      index++;
      if (seen.add(problem.question)) out.add(problem);
    }
    return out;
  }

  List<MathProblem> _generateQuadraticInterceptEquation(int count) {
    final out = <MathProblem>[];
    final seen = <String>{};
    var index = 0;
    while (out.length < count && index < count * 20) {
      final r1 = const [-4, -3, -2, -1, 1, 2, 3][index % 7];
      var r2 = const [-2, -1, 1, 2, 3, 4][(index ~/ 7) % 6];
      if (r1 == r2) r2 += 2;
      // r1=−r2이면 {r1, r2}와 {−r1, −r2}가 같은 집합이라 오답이 정답과 겹친다.
      if (r1 == -r2 || r2 == 0) {
        index++;
        continue;
      }
      final a = const [1, -1, 2][(index ~/ 42) % 3];
      final b = -a * (r1 + r2);
      final c = a * r1 * r2;
      final equation = _formatStandardQuadratic(a, b, c);
      final problem = switch (index % 5) {
        0 => _quadraticMc(
          question: '이차함수 $equation의 x절편은?',
          answer: 1,
          // 순서와 무관한 집합으로 비교해 정답과 같은 오답을 막는다.
          options: _unorderedRootOptions(r1, r2, [
            [-r1, -r2],
            [r1, -r2],
            [-r1, r2],
            [r1 + 1, r2 + 1],
            [r1 - 1, r2 - 1],
          ]),
          summary:
              '【적용공식】\n'
              'x절편 = y=0의 실근\n\n'
              '정답: 1',
          explanation: '$equation에서 y=0이면 해가 x=$r1, $r2입니다.',
        ),
        1 => _quadraticMc(
          question: '$equation이 x축과 만나는 점은?',
          answer: 1,
          options: [
            '($r1,0),($r2,0)',
            '(0,$r1),(0,$r2)',
            '($r1,$r2)',
            '($r2,0),(${-r1},0)',
          ],
          summary:
              '【적용공식】\n'
              '교점 (r,0)\n\n'
              '정답: 1',
          explanation: 'x절편 $r1, $r2이므로 교점은 ($r1,0), ($r2,0)입니다.',
        ),
        _ => _quadraticMc(
          question: '이차함수 $equation의 x절편을 구하려면 어떤 이차방정식을 풀어야 하나요?',
          answer: 1,
          options: [
            '${equation.substring(2)}=0',
            '${equation.substring(2)}=1',
            '${_formatStandardQuadratic(a, -b, c).substring(2)}=0',
            '${equation.substring(2)}=x',
          ],
          summary:
              '【적용공식】\n'
              'x축에서는 y=0\n\n'
              '정답: 1',
          explanation:
              'x절편은 y=0인 점입니다. 따라서 ${equation.substring(2)}=0을 풉니다. 해는 $r1, $r2입니다.',
        ),
      };
      index++;
      if (seen.add(problem.question)) out.add(problem);
    }
    return out;
  }

  List<MathProblem> _generateQuadraticDiscriminantGraph(int count) {
    final rng = Random(levelIdSeed('M-FN-22'));
    final out = <MathProblem>[];
    final seen = <String>{};
    var index = 0;

    const positiveCases = [
      (1, -5, 6),
      (1, 5, -6), // 꼭짓점 y≈-12.25 — 격자 자동 확장 검증 케이스
      (1, 3, -4),
      (2, -7, 3),
      (-1, 2, 3),
      (1, 0, -9),
      (3, -2, -1),
    ];
    const zeroCases = [
      (1, -4, 4),
      (1, 6, 9),
      (2, -8, 8),
      (-1, -2, -1),
      (3, 6, 3),
      (-2, 4, -2),
    ];
    const negativeCases = [
      (1, 1, 1),
      (1, -2, 5),
      (2, 2, 3),
      (-1, 4, -8),
      (3, -2, 2),
      (-2, -2, -4),
    ];
    final allCases = [...positiveCases, ...zeroCases, ...negativeCases];

    while (out.length < count && index < count * 30) {
      final type = index % 6;
      final coefficients = allCases[(index ~/ 6) % allCases.length];
      final problem = switch (type) {
        0 => _quadraticDiscriminantIntersectionCountProblem(
          coefficients.$1,
          coefficients.$2,
          coefficients.$3,
        ),
        1 => _quadraticDiscriminantPositionProblem(
          coefficients.$1,
          coefficients.$2,
          coefficients.$3,
        ),
        2 => _quadraticDiscriminantSignProblem(
          coefficients.$1,
          coefficients.$2,
          coefficients.$3,
        ),
        3 => _quadraticDiscriminantTangentKProblem(index ~/ 6),
        4 => _quadraticDiscriminantRootCountProblem(
          coefficients.$1,
          coefficients.$2,
          coefficients.$3,
        ),
        _ => _quadraticDiscriminantVertexRelationProblem(index ~/ 6, rng),
      };
      index++;
      if (seen.add(problem.question)) out.add(problem);
    }

    return out;
  }

  MathProblem _quadraticDiscriminantIntersectionCountProblem(
    int a,
    int b,
    int c,
  ) {
    final d = _discriminant(a, b, c);
    final countText = d > 0
        ? '2점'
        : d == 0
        ? '1점'
        : '0점';
    return _quadraticMc(
      question:
          '이차함수 ${_formatStandardQuadratic(a, b, c)}의 그래프는 x축과 몇 점에서 만나나요?',
      answer: 1,
      options: [
        countText,
        d > 0 ? '1점' : '2점',
        d < 0 ? '1점' : '0점',
        '무수히 많은 점',
      ],
      explanation: _discriminantDualExplanation(
        a: a,
        b: b,
        c: c,
        d: d,
        conclusion: '교점 수 = $countText',
        detailExtra: '그래프에서 x축과 만나는 점의 개수를 확인하세요.',
      ),
      extras: _quadraticRefExtras(a: a, b: b, c: c, showVertex: true),
    );
  }

  MathProblem _quadraticDiscriminantPositionProblem(int a, int b, int c) {
    final d = _discriminant(a, b, c);
    final correct = d > 0
        ? 'x축과 서로 다른 두 점에서 만난다'
        : d == 0
        ? 'x축에 접한다'
        : 'x축과 만나지 않는다';
    return _quadraticMc(
      question: '${_formatStandardQuadratic(a, b, c)}의 그래프와 x축의 위치 관계로 알맞은 것은?',
      answer: 2,
      options: [
        '항상 x축 위에 있다',
        correct,
        d == 0 ? 'x축과 만나지 않는다' : 'x축에 접한다',
        d > 0 ? 'x축과 만나지 않는다' : '서로 다른 두 점에서 만난다',
      ],
      explanation: _discriminantDualExplanation(
        a: a,
        b: b,
        c: c,
        d: d,
        conclusion: correct,
        detailExtra: 'y=0을 대입한 이차방정식의 실근이 곧 교점입니다.',
      ),
      extras: _quadraticRefExtras(a: a, b: b, c: c, showVertex: true),
    );
  }

  MathProblem _quadraticDiscriminantSignProblem(int a, int b, int c) {
    final d = _discriminant(a, b, c);
    final sign = d > 0
        ? 'D>0'
        : d == 0
        ? 'D=0'
        : 'D<0';
    return _quadraticMc(
      question: '${_formatStandardQuadratic(a, b, c)}가 x축과 만나는 방식을 판별식으로 나타내면?',
      answer: 3,
      options: [
        d == 0 ? 'D<0' : 'D=0',
        d > 0 ? 'D<0' : 'D>0',
        sign,
        '판별식으로 알 수 없다',
      ],
      explanation: _discriminantDualExplanation(
        a: a,
        b: b,
        c: c,
        d: d,
        conclusion: sign,
        detailExtra: 'D의 부호만으로 교점 개형(2점·접함·없음)을 바로 판별합니다.',
      ),
      extras: _quadraticRefExtras(a: a, b: b, c: c, showVertex: true),
    );
  }

  MathProblem _quadraticDiscriminantTangentKProblem(int index) {
    const cases = [(1, -6), (1, -4), (3, -6), (2, 4), (3, 6), (1, 2)];
    final (a, b) = cases[index % cases.length];
    final k = b * b ~/ (4 * a);
    final equation = _formatQuadraticWithK(a, b);
    return _quadraticMc(
      question: '이차함수 $equation가 x축에 접하도록 하는 k값은?',
      answer: 4,
      options: ['${-k}', '${k + a}', '${k - a}', '$k'],
      explanation:
          'x축에 접하려면 D=0입니다. $a x²의 계수와 b=$b에 대해 '
          'D=$b²-4×$a×k=0이므로 k=$k입니다.',
    );
  }

  MathProblem _quadraticDiscriminantRootCountProblem(int a, int b, int c) {
    final d = _discriminant(a, b, c);
    final correct = d > 0
        ? '서로 다른 두 실근'
        : d == 0
        ? '중근 1개'
        : '실근 없음';
    return _quadraticMc(
      question: '${_formatStandardQuadratic(a, b, c).substring(2)}=0의 실근 개수는?',
      answer: 1,
      options: [
        correct,
        d > 0 ? '중근 1개' : '서로 다른 두 실근',
        d < 0 ? '중근 1개' : '실근 없음',
        '항상 2개',
      ],
      explanation: _discriminantDualExplanation(
        a: a,
        b: b,
        c: c,
        d: d,
        conclusion: correct,
        detailExtra: '그래프의 x절편 개수 = 이차방정식의 실근 개수입니다.',
      ),
      extras: _quadraticRefExtras(a: a, b: b, c: c, showVertex: true),
    );
  }

  MathProblem _quadraticDiscriminantVertexRelationProblem(
    int index,
    Random rng,
  ) {
    final a = index.isEven ? 1 : -1;
    final p = [-3, -2, -1, 1, 2, 3][rng.nextInt(6)];
    final q = a > 0 ? [-5, 0, 4][index % 3] : [-4, 0, 5][index % 3];
    final relation = q == 0
        ? 'x축에 접한다'
        : (a > 0 && q < 0) || (a < 0 && q > 0)
        ? 'x축과 서로 다른 두 점에서 만난다'
        : 'x축과 만나지 않는다';
    return _quadraticMc(
      question:
          '꼭짓점이 ($p,$q)이고 ${a > 0 ? '아래로 볼록' : '위로 볼록'}인 이차함수의 그래프와 x축의 위치 관계는?',
      answer: 2,
      options: [
        q == 0 ? 'x축과 만나지 않는다' : 'x축에 접한다',
        relation,
        relation == 'x축과 서로 다른 두 점에서 만난다' ? 'x축과 만나지 않는다' : '서로 다른 두 점에서 만난다',
        '판별식과 관계없다',
      ],
      explanation:
          '꼭짓점이 x축 위에 있으면 접하고, 포물선이 x축을 가로지를 수 있는 방향이면 두 점에서 만납니다. '
          '이 경우 $relation.',
      extras: _quadraticVertexExtras(a: a, p: p, q: q, showVertex: true),
    );
  }

  List<MathProblem> _generateQuadraticMaxMin(int count) {
    final out = <MathProblem>[];
    final seen = <String>{};
    var index = 0;
    while (out.length < count && index < count * 20) {
      final a = const [-3, -2, -1, 1, 2, 3][index % 6];
      final p = const [-3, -2, -1, 1, 2, 3][(index ~/ 6) % 6];
      final q = const [-6, -3, 0, 2, 5][(index ~/ 36) % 5];
      final problem = _quadraticVertexMaxMinProblem(a, p, q);
      index++;
      if (seen.add(problem.question)) out.add(problem);
    }
    return out;
  }

  List<MathProblem> _generateQuadraticRestrictedDomain(int count) {
    final out = <MathProblem>[];
    final seen = <String>{};
    var index = 0;
    while (out.length < count && index < count * 20) {
      final a = const [1, -1, 2, -2][index % 4];
      final p = const [-2, -1, 0, 1, 2][(index ~/ 4) % 5];
      final q = const [-3, 0, 4][(index ~/ 20) % 3];
      final left = p - const [1, 2, 3][(index ~/ 60) % 3];
      final right = p + const [1, 2, 3][(index ~/ 180) % 3];
      final askMax = index.isEven;
      final problem = _quadraticRestrictedDomainProblem(
        a,
        p,
        q,
        left,
        right,
        askMax: askMax,
      );
      index++;
      if (seen.add(problem.question)) out.add(problem);
    }
    return out;
  }

  MathProblem _quadraticRestrictedDomainProblem(
    int a,
    int p,
    int q,
    int left,
    int right, {
    required bool askMax,
  }) {
    final equation = _formatVertexEquation(a, p, q);
    final values = <int>[
      a * (left - p) * (left - p) + q,
      a * (right - p) * (right - p) + q,
      if (left <= p && p <= right) q,
    ];
    final answer = askMax
        ? values.reduce((a, b) => a > b ? a : b)
        : values.reduce((a, b) => a < b ? a : b);
    return _quadraticMc(
      question: '$equation, $left≤x≤$right에서 ${askMax ? '최댓값' : '최솟값'}은?',
      answer: 1,
      options: _numberChoiceOptions(answer, [values.first, values[1], q]),
      explanation:
          '제한된 정의역에서는 양 끝값과 포함된 꼭짓점 값을 비교합니다. '
          'x=$left일 때 ${values.first}, x=$right일 때 ${values[1]}, 꼭짓점 값은 $q입니다.',
      extras: _quadraticVertexExtras(a: a, p: p, q: q, showVertex: true),
    );
  }

  List<MathProblem> _generateQuadraticFromVertexPoint(int count) {
    final out = <MathProblem>[];
    final seen = <String>{};
    var index = 0;
    while (out.length < count && index < count * 20) {
      final a = const [-3, -2, -1, 1, 2, 3][index % 6];
      final p = const [-3, -2, -1, 1, 2, 3][(index ~/ 6) % 6];
      final q = const [-4, -1, 2, 5][(index ~/ 36) % 4];
      final dx = const [1, 2][(index ~/ 144) % 2];
      final x = p + dx;
      final y = a * dx * dx + q;
      final correct = _formatVertexEquation(a, p, q);
      final options = [
        correct,
        _formatVertexEquation(a + (a > 0 ? 1 : -1), p, q),
        _formatVertexEquation(-a, p, q),
        _formatVertexEquation(a, -p, q),
      ];
      final problem = _quadraticMc(
        question: '꼭짓점이 ($p,$q)이고 점 ($x,$y)를 지나는 이차함수는?',
        answer: 1,
        options: options,
        explanation:
            'y=a(x${_signedShift(-p)})²${_signedConstant(q)}에 ($x,$y)를 대입하면 a=$a입니다.',
        // 주어진 꼭짓점·점만 표시 (정답 곡선 비노출)
        extras: FunctionProblemExtras(
          kind: FunctionQuizKind.quadraticGraphChoice,
          graphPoint1: GridPoint(p, q),
          graphPoint2: GridPoint(x, y),
          showPointCoordinates: true,
        ),
      );
      index++;
      if (seen.add(problem.question)) out.add(problem);
    }
    return out;
  }

  List<MathProblem> _generateQuadraticFromRootsPoint(int count) {
    final out = <MathProblem>[];
    final seen = <String>{};
    var index = 0;
    while (out.length < count && index < count * 20) {
      final r1 = const [-4, -3, -2, -1, 1, 2][index % 6];
      var r2 = const [-1, 1, 2, 3, 4][(index ~/ 6) % 5];
      if (r1 == r2) r2 += 2;
      final a = const [-2, -1, 1, 2, 3][(index ~/ 30) % 5];
      final y0 = a * r1 * r2;
      final correct = _formatRootEquation(a, r1, r2);
      final problem = _quadraticMc(
        question: 'x절편이 $r1, $r2이고 점 (0,$y0)을 지나는 이차함수는?',
        answer: 1,
        options: [
          correct,
          _formatRootEquation(-a, r1, r2),
          _formatRootEquation(a, -r1, r2),
          _formatRootEquation(a, r1, -r2),
        ],
        explanation:
            'x절편이 $r1, $r2이면 y=a(x${_signedShift(-r1)})(x${_signedShift(-r2)})이고, (0,$y0)을 대입하면 a=$a입니다.',
        extras: FunctionProblemExtras(
          kind: FunctionQuizKind.quadraticGraphChoice,
          graphPoint1: GridPoint(r1, 0),
          graphPoint2: GridPoint(r2, 0),
          // y절편 점 — graphPoint 2개만 지원하므로 lattice로 추가
          latticePoints: [GridPoint(0, y0)],
          showLatticeDots: true,
          showPointCoordinates: true,
        ),
      );
      index++;
      if (seen.add(problem.question)) out.add(problem);
    }
    return out;
  }

  List<MathProblem> _generateQuadraticEquationFromGraph(int count) {
    final rng = Random(levelIdSeed('M-FN-27'));
    final pool = <MathProblem>[];

    void addProblem({
      required String question,
      required int a,
      required int p,
      required int q,
      required String explanation,
    }) {
      // 그래프 좌표평면을 ±10으로 고정하므로 핵심 점인 꼭짓점과
      // y절편이 격자 밖으로 나가는 조합은 문제로 만들지 않는다.
      final yIntercept = a * p * p + q;
      if (p.abs() > 10 || q.abs() > 10 || yIntercept.abs() > 10) return;
      final correct = _formatVertexEquation(a, p, q);
      final wrongs = <String>{
        _formatVertexEquation(-a, p, q),
        _formatVertexEquation(a, -p, q),
        _formatVertexEquation(a, p, -q),
        _formatVertexEquation(a.sign * (a.abs() + 1), p, q),
        _formatVertexEquation(a, p + (p >= 0 ? 1 : -1), q),
        _formatVertexEquation(a, p, q + (q >= 0 ? 1 : -1)),
      }..remove(correct);
      final options = [correct, ...wrongs.take(3)]..shuffle(rng);
      pool.add(
        _quadraticMc(
          question: question,
          answer: options.indexOf(correct) + 1,
          options: options,
          explanation: explanation,
          // 그래프 보고 식: 정답 포물선을 오른 탭에 표시
          extras: _quadraticVertexExtras(a: a, p: p, q: q, showVertex: true),
        ),
      );
    }

    for (final p in const [-3, -2, -1, 0, 1, 2, 3]) {
      for (final q in const [-4, -2, -1, 1, 2, 3, 4]) {
        for (final a in const [1, -1, 2, -2]) {
          if (pool.length >= 24) break;
          addProblem(
            question:
                '그래프의 꼭짓점이 ($p,$q)이고 ${a > 0 ? '아래로 볼록' : '위로 볼록'}입니다. 알맞은 식은?',
            a: a,
            p: p,
            q: q,
            explanation:
                '꼭짓점이 ($p,$q)이면 y=a(x${_signedShift(-p)})²${_signedConstant(q)}입니다.\n'
                '${a > 0 ? '아래로 볼록' : '위로 볼록'}이므로 a는 ${a > 0 ? '양수' : '음수'}입니다.',
          );
        }
        if (pool.length >= 24) break;
      }
      if (pool.length >= 24) break;
    }

    for (final p in const [-3, -2, -1, 1, 2, 3]) {
      for (final q in const [-3, -2, 1, 2, 3]) {
        for (final a in const [1, -1]) {
          if (pool.length >= 48) break;
          final yIntercept = a * p * p + q;
          addProblem(
            question: '그래프의 꼭짓점이 ($p,$q)이고 y절편이 $yIntercept입니다. 알맞은 식은?',
            a: a,
            p: p,
            q: q,
            explanation:
                '꼭짓점형은 y=a(x${_signedShift(-p)})²${_signedConstant(q)}입니다.\n'
                'x=0을 대입하면 y=$yIntercept가 되어야 하므로 a=$a입니다.',
          );
        }
        if (pool.length >= 48) break;
      }
      if (pool.length >= 48) break;
    }

    for (final p in const [-2, -1, 0, 1, 2]) {
      for (final d in const [1, 2, 3]) {
        for (final a in const [1, -1]) {
          if (pool.length >= 60) break;
          final q = -a * d * d;
          final leftRoot = p - d;
          final rightRoot = p + d;
          addProblem(
            question:
                '그래프의 꼭짓점이 ($p,$q), x절편이 $leftRoot와 $rightRoot입니다. 알맞은 식은?',
            a: a,
            p: p,
            q: q,
            explanation:
                'x절편이 꼭짓점의 축 x=$p을 기준으로 같은 거리 $d만큼 떨어져 있습니다.\n'
                '꼭짓점형 y=a(x${_signedShift(-p)})²${_signedConstant(q)}에서 x=$leftRoot 또는 $rightRoot일 때 y=0이 됩니다.',
          );
        }
        if (pool.length >= 60) break;
      }
      if (pool.length >= 60) break;
    }

    // 꼭짓점형에서 멈추지 않고 기본형 y=ax²+bx+c로 정리하는 유형도
    // 함께 연습한다. 그래프의 꼭짓점과 y절편을 읽어 a, b, c를 확정한다.
    for (final p in const [-3, -2, -1, 1, 2, 3]) {
      for (final q in const [-3, -2, 1, 2, 3]) {
        for (final a in const [1, -1, 2, -2]) {
          if (pool.length >= 84) break;
          final b = -2 * a * p;
          final c = a * p * p + q;
          if (b.abs() > 10 || c.abs() > 10) continue;
          final standard = _formatStandardQuadratic(a, b, c);
          final wrongs = <String>{
            _formatStandardQuadratic(-a, b, c),
            _formatStandardQuadratic(a, -b, c),
            _formatStandardQuadratic(a, b, -c),
            _formatStandardQuadratic(a, b + 1, c),
          }..remove(standard);
          final options = [standard, ...wrongs.take(3)]..shuffle(rng);
          pool.add(
            _quadraticMc(
              question:
                  '그래프의 꼭짓점이 ($p,$q)이고 y절편이 $c입니다. 기본형 y=ax²+bx+c로 나타낸 식은?',
              answer: options.indexOf(standard) + 1,
              options: options,
              explanation:
                  '꼭짓점형은 y=a(x${_signedShift(-p)})²${_signedConstant(q)}입니다. '
                  '전개하면 $standard이므로 기본형의 a, b, c는 각각 $a, $b, $c입니다.',
              extras: _quadraticVertexExtras(
                a: a,
                p: p,
                q: q,
                showVertex: true,
              ),
            ),
          );
        }
        if (pool.length >= 84) break;
      }
      if (pool.length >= 84) break;
    }

    return _cycleQuadratic(count, 'M-FN-27', pool);
  }

  List<MathProblem> _generateQuadraticApplication(int count) {
    final out = <MathProblem>[];
    final seen = <String>{};
    var index = 0;

    // 더 많은 파라미터 조합으로 60~80개 이상 생성 가능하게 확장
    while (out.length < count && index < count * 30) {
      final type = index % 5; // 5가지 유형으로 확장
      final problem = switch (type) {
        0 => _quadraticRectangleApplication(index ~/ 5),
        1 => _quadraticProjectileApplication(index ~/ 5),
        2 => _quadraticRevenueApplication(index ~/ 5),
        3 => _quadraticFenceApplication(index ~/ 5),
        _ => _quadraticBoxVolumeApplication(index ~/ 5), // 새로 추가한 유형
      };
      index++;
      if (seen.add(problem.question)) out.add(problem);
    }
    return out;
  }

  /// 이차함수 응용(M-FN-28) 해설: 올바른 적용공식(축·꼭짓점)으로 2단 해설을 만든다.
  String _quadAppExp(String formula, String body) {
    final lines = body
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    return HighGeometryExplanation.build(
      formula: formula,
      steps: lines,
      solutionSteps: lines.join('\n'),
    );
  }

  /// 두 수의 합이 일정할 때 곱의 최대 (완전제곱 / 이차함수 꼭짓점)
  MathProblem _quadraticBoxVolumeApplication(int index) {
    // 합 S = 짝수 → 최대곱이 정수 꼭짓점에서 깔끔히 떨어짐
    final sum = 10 + (index % 12) * 2; // 10..32 짝수
    final best = sum ~/ 2; // x + y = sum, y=sum-x → P=x(sum-x), 축 x=sum/2
    final maxProduct = best * (sum - best);
    final options = _numberChoiceOptions(best, [best - 1, best + 1, sum]);
    final answerIndex = options.indexOf('$best') + 1;
    return _quadraticMc(
      question:
          '두 수의 합이 $sum일 때 곱이 최대가 되는 한 수의 값은?\n'
          '(한 수를 x라 하면 곱 y=x($sum-x))',
      answer: answerIndex,
      options: options,
      explanation:
          _quadAppExp("y = ax² + bx + c (a<0) 는 축 x = −b/(2a) 에서 최댓값", 'y=x($sum-x)=-x²+${sum}x 이고,\n'
          '축 x=${sum}/2=$best에서 최댓값 y=$maxProduct입니다.\n'
          '(합이 일정한 두 수의 곱은 두 수가 같을 때 최대)'),
    );
  }

  MathProblem _quadraticRectangleApplication(int index) {
    final halfPerimeter = const [
      8,
      10,
      12,
      14,
      16,
      18,
      20,
      22,
      24,
      26,
      28,
      30,
    ][index % 12];
    final best = halfPerimeter ~/ 2;

    final options = _numberChoiceOptions(best, [
      best - 1,
      best + 1,
      halfPerimeter,
    ]);
    final answerIndex = options.indexOf('$best') + 1;

    return _quadraticMc(
      question:
          '둘레가 ${halfPerimeter * 2}인 직사각형의 넓이를 y, 한 변을 x라 하면 y=x($halfPerimeter-x)입니다. 넓이가 최대가 되는 x는?',
      answer: answerIndex,
      options: options,
      explanation:
          _quadAppExp("y = ax² + bx + c (a<0) 는 축 x = −b/(2a) 에서 최댓값", 'y=-x²+${halfPerimeter}x의 축은 x=$best이므로 '
          '최대 넓이는 ${best * (halfPerimeter - best)}이고, x=$best에서 최대입니다.'),
    );
  }

  MathProblem _quadraticProjectileApplication(int index) {
    final v = const [
      10,
      20,
      30,
      40,
      50,
      60,
      70,
      80,
      90,
      100,
      110,
      120,
    ][index % 12];
    final t = v ~/ 10;
    final height = 5 * t * t;

    // 중복 보기 방지: _numberChoiceOptions 사용
    final options = _numberChoiceOptions(height, [height - 5, height + 5, v]);

    // 정답 위치 찾기
    final answerIndex = options.indexOf('$height') + 1;

    return _quadraticMc(
      question: '높이 y=-5t²+${v}t인 물체의 최고 높이는?',
      answer: answerIndex,
      options: options,
      explanation: _quadAppExp("y = ax² + bx + c (a<0) 는 축 x = −b/(2a) 에서 최댓값", '축은 t=-$v/(2×-5)=$t이고, y=-5×$t²+$v×$t=$height입니다.'),
    );
  }

  MathProblem _quadraticRevenueApplication(int index) {
    final price = const [
      6,
      8,
      10,
      12,
      14,
      16,
      18,
      20,
      22,
      24,
      26,
      28,
    ][index % 12];
    final best = price ~/ 2;

    final options = _numberChoiceOptions(best, [best - 1, price, best + 1]);
    final answerIndex = options.indexOf('$best') + 1;

    return _quadraticMc(
      question: '수익이 y=x($price-x)로 나타날 때 수익이 최대가 되는 x값은?',
      answer: answerIndex,
      options: options,
      explanation:
          _quadAppExp("y = ax² + bx + c (a<0) 는 축 x = −b/(2a) 에서 최댓값", 'y=-x²+${price}x의 축은 x=$best입니다. 따라서 x=$best에서 수익이 최대입니다.'),
    );
  }

  MathProblem _quadraticFenceApplication(int index) {
    // total이 4의 배수가 아니면 축 total/4 가 정수가 아님 → 정수 답 오차 발생
    final total = const [
      16,
      20,
      24,
      28,
      32,
      36,
      40,
      44,
      48,
      52,
      56,
      60,
    ][index % 12];
    final best = total ~/ 4; // = total/4 정확히
    final other = total ~/ 2 - best; // 벽과 평행한 변

    final options = _numberChoiceOptions(best, [best - 2, best - 1, other]);
    final answerIndex = options.indexOf('$best') + 1;

    return _quadraticMc(
      question:
          '한쪽 벽을 이용해 울타리 $total m로 직사각형 공간을 만들 때, 벽과 수직인 한 변 x가 몇 m이면 넓이가 최대인가요?',
      answer: answerIndex,
      options: options,
      explanation:
          _quadAppExp("y = ax² + bx + c (a<0) 는 축 x = −b/(2a) 에서 최댓값", '넓이는 y=x($total-2x)=-2x²+${total}x이고, 축은 x=$total/4=$best입니다.\n'
          '이때 벽과 평행한 변은 ${total - 2 * best} m입니다.'),
    );
  }

  String _formatVertexEquation(int a, int p, int q) {
    final aPart = switch (a) {
      1 => '',
      -1 => '-',
      _ => '$a',
    };
    final xPart = p == 0 ? 'x²' : '(x${_signedShift(-p)})²';
    return 'y=$aPart$xPart${_signedConstant(q)}';
  }

  String _formatRootEquation(int a, int r1, int r2) {
    final aPart = switch (a) {
      1 => '',
      -1 => '-',
      _ => '$a',
    };
    return 'y=$aPart(x${_signedShift(-r1)})(x${_signedShift(-r2)})';
  }

  List<String> _numberChoiceOptions(int answer, List<int> distractors) {
    final values = <int>[answer, ...distractors, answer + 1, answer - 1];
    final unique = <int>[];
    for (final value in values) {
      if (!unique.contains(value)) unique.add(value);
      if (unique.length == 4) break;
    }
    return [for (final value in unique) '$value'];
  }

  /// 음수는 실제 마이너스(−)로 쓴다. 예) -3 → −3
  String _minusText(int value) => value < 0 ? '−${-value}' : '$value';

  /// 곱셈 해설에서 음수는 괄호로 감싼다. 예) 2×(−2)
  String _parenNeg(int value) => value < 0 ? '(−${-value})' : '$value';

  /// 두 근 보기 — 순서 무관 집합으로 비교해 정답과 같은 오답을 막는다. 첫 항이 정답.
  List<String> _unorderedRootOptions(
    int r1,
    int r2,
    List<List<int>> candidates,
  ) {
    String key(int x, int y) => x <= y
        ? '${_minusText(x)}, ${_minusText(y)}'
        : '${_minusText(y)}, ${_minusText(x)}';
    final out = <String>[key(r1, r2)];
    for (final c in candidates) {
      if (c[0] == c[1]) continue;
      final k = key(c[0], c[1]);
      if (out.contains(k)) continue;
      out.add(k);
      if (out.length == 4) break;
    }
    return out;
  }

  String _signedShift(int value) {
    if (value == 0) return '';
    return value > 0 ? '+$value' : '$value';
  }

  String _signedConstant(int value) {
    if (value == 0) return '';
    return value > 0 ? '+$value' : '$value';
  }

  FunctionProblemExtras? _fn29PointExtras(
    int x,
    int y, {
    required bool showGraph,
  }) {
    if (!showGraph) return null;
    return FunctionProblemExtras(
      kind: FunctionQuizKind.linearFromTwoPoints,
      latticePoints: [GridPoint(x, y)],
      targetPoint: GridPoint(x, y),
      showGraph: true,
      showLatticeDots: true,
      showPointCoordinates: true,
    );
  }

  MathProblem _fn29Key({
    required String question,
    required String answer,
    required String left,
    required String right,
    FunctionProblemExtras? extras,
  }) {
    return MathProblem(
      question: '$question\n(정수)',
      answer: answer,
      explanation: DualPaneText.encode(left, right),
      symbols: const ['-'],
      functionExtras: extras,
    );
  }

  MathProblem _fn29Mc({
    required String question,
    required int answer,
    required List<String> options,
    required String left,
    required String right,
    FunctionProblemExtras? extras,
  }) {
    return _quadraticMc(
      question: question,
      answer: answer,
      options: options,
      summary: left,
      explanation: right,
      extras: extras,
    );
  }

  (int, int) _fn29OffAxis(Random rng, {int max = 5}) {
    int x, y;
    do {
      x = rng.nextInt(max * 2 + 1) - max;
      y = rng.nextInt(max * 2 + 1) - max;
    } while (x == 0 || y == 0);
    return (x, y);
  }

  List<MathProblem> _generateCoordinateReading(int count) {
    final rng = Random(levelIdSeed('M-FN-29') ^ 0xf29);
    final out = <MathProblem>[];
    final seen = <String>{};
    void add(MathProblem? p) {
      if (p == null || out.length >= count) return;
      if (seen.add(p.question)) out.add(p);
    }

    var guard = 0;
    while (out.length < 5 && out.length < count && guard < 80) {
      guard++;
      add(_fn29One(rng, type: guard % 4, showGraph: true));
    }
    var i = 0;
    while (out.length < count && i < count * 40) {
      add(_fn29One(rng, type: i % 8, showGraph: false));
      i++;
    }
    return out;
  }

  MathProblem? _fn29One(
    Random rng, {
    required int type,
    required bool showGraph,
  }) {
    switch (type % 8) {
      case 0:
        final (x, y) = _fn29OffAxis(rng, max: showGraph ? 5 : 8);
        final q = x > 0 && y > 0
            ? '제1사분면'
            : x < 0 && y > 0
            ? '제2사분면'
            : x < 0 && y < 0
            ? '제3사분면'
            : '제4사분면';
        const opts = ['제1사분면', '제2사분면', '제3사분면', '제4사분면'];
        final idx = opts.indexOf(q) + 1;
        return _fn29Mc(
          question: '점 ($x, $y)은 어느 사분면에 있는가?',
          answer: idx,
          options: opts,
          left:
              '【적용공식】\n'
              '(+,+) 1 · (−,+) 2\n'
              '(−,−) 3 · (+,−) 4\n\n'
              '정답: $idx\n한 줄: 부호 두 개로 칸을 고른다',
          right:
              'x=$x, y=$y입니다. 0이 없으므로 사분면입니다. $q입니다. '
              '축 위와 원점은 사분면이 아닙니다.',
          extras: _fn29PointExtras(x, y, showGraph: showGraph),
        );
      case 1:
        final locKind = rng.nextInt(3);
        int x;
        int y;
        late final String correct;
        late final String why;
        if (locKind == 0) {
          x = 0;
          y = 0;
          correct = '원점';
          why = '(0, 0)은 두 축이 만나는 원점입니다. 축 위에 있기도 하지만 이름은 원점입니다.';
        } else if (locKind == 1) {
          x = rng.nextInt(5) + 1;
          if (rng.nextBool()) x = -x;
          y = 0;
          correct = 'x축 위의 점';
          why = 'y=0이고 x≠0이므로 x축 위의 점입니다. 원점과는 구분합니다. 사분면이 아닙니다.';
        } else {
          x = 0;
          y = rng.nextInt(5) + 1;
          if (rng.nextBool()) y = -y;
          correct = 'y축 위의 점';
          why = 'x=0이고 y≠0이므로 y축 위의 점입니다. 원점과는 구분합니다. 사분면이 아닙니다.';
        }
        const opts = ['y축 위의 점', 'x축 위의 점', '제2사분면의 점', '원점'];
        final idx = opts.indexOf(correct) + 1;
        if (idx < 1) return null;
        return _fn29Mc(
          question: '점 ($x, $y)에 대한 설명으로 옳은 것은?',
          answer: idx,
          options: opts,
          left:
              '【적용공식】\n'
              'y=0, x≠0 → x축\n'
              'x=0, y≠0 → y축\n'
              '(0,0) → 원점\n\n'
              '정답: $idx\n한 줄: 0이 있으면 사분면이 아니다',
          right: why,
          extras: _fn29PointExtras(x, y, showGraph: showGraph),
        );
      case 2:
        final x = rng.nextInt(13) - 6;
        int y;
        do {
          y = rng.nextInt(13) - 6;
        } while (y == x);
        return _fn29Key(
          question: '점 ($x, $y)의 y좌표를 구하세요.',
          answer: '$y',
          left:
              '【적용공식】\n'
              '(x, y)에서 둘째 수가 y\n\n'
              '정답 $y\n한 줄: 세로는 두 번째',
          right: '점 (x, y)에서 y좌표는 두 번째 수이므로 $y입니다. 첫 수 $x와 순서를 바꾸지 않습니다.',
          extras: _fn29PointExtras(x, y, showGraph: showGraph),
        );
      case 3:
        final y = rng.nextInt(13) - 6;
        int x;
        do {
          x = rng.nextInt(13) - 6;
        } while (x == y);
        return _fn29Key(
          question: '점 ($x, $y)의 x좌표를 구하세요.',
          answer: '$x',
          left:
              '【적용공식】\n'
              '(x, y)에서 첫 수가 x\n\n'
              '정답 $x\n한 줄: 가로는 첫 번째',
          right: '점 (x, y)에서 x좌표는 첫 번째 수이므로 $x입니다.',
          extras: _fn29PointExtras(x, y, showGraph: showGraph),
        );
      case 4:
        final (x, y) = _fn29OffAxis(rng, max: 6);
        final correct = '($x, $y)';
        final options = <String>[
          correct,
          '($y, $x)',
          '(${-x}, $y)',
          '($x, ${-y})',
        ];
        if (options.toSet().length < 4) {
          options[3] = '(${y.abs() == x.abs() ? x + 1 : y}, $x)';
        }
        final unique = <String>[];
        for (final o in options) {
          if (!unique.contains(o)) unique.add(o);
        }
        if (unique.length < 4) return null;
        final four = unique.take(4).toList();
        final idx = four.indexOf(correct) + 1;
        return _fn29Mc(
          question: '그래프에서 점 A가 x=$x, y=$y의 위치에 있습니다. 점 A의 좌표는?',
          answer: idx,
          options: four,
          left:
              '【적용공식】\n'
              '좌표는 (x, y)\n'
              '가로 먼저, 세로 나중\n\n'
              '정답: $idx\n한 줄: (y, x)와 바꾸지 않는다',
          right: '좌표는 x를 먼저, y를 나중에 쓰므로 ($x, $y)입니다. ($y, $x)는 다른 점입니다.',
        );
      case 5:
        final toYAxis = rng.nextBool();
        int a;
        do {
          a = rng.nextInt(11) - 5;
        } while (a == 0);
        final other = rng.nextBool()
            ? rng.nextInt(5) + 1
            : -(rng.nextInt(5) + 1);
        final x = toYAxis ? a : other;
        final y = toYAxis ? other : a;
        final dist = a.abs();
        final axis = toYAxis ? 'y축' : 'x축';
        return _fn29Key(
          question: '점 ($x, $y)의 $axis까지의 거리는 얼마인가요?',
          answer: '$dist',
          left:
              '【적용공식】\n'
              'y축까지 가로 거리 = |x|\n'
              'x축까지 세로 거리 = |y|\n'
              '거리는 0 이상\n\n'
              '정답 $dist\n한 줄: 좌표의 부호가 아니라 길이',
          right: toYAxis
              ? 'y축까지의 가로 거리는 x좌표의 절댓값이므로 |$x|=$dist입니다. x좌표 $x 자체와 구분합니다.'
              : 'x축까지의 세로 거리는 y좌표의 절댓값이므로 |$y|=$dist입니다. y좌표 $y 자체와 구분합니다.',
        );
      case 6:
        final step = rng.nextBool() ? 2 : 3;
        int cx, cy;
        do {
          cx = rng.nextInt(3) + 1;
          cy = rng.nextInt(3) + 1;
        } while (cx == cy);
        final down = rng.nextBool();
        final x = cx * step;
        final y = down ? -cy * step : cy * step;
        final dirY = down ? '아래' : '위';
        final correct = '($x,$y)';
        final options = <String>[
          '($cx,${down ? -cy : cy})',
          correct,
          '(${-x},${-y})',
          '($y,$x)',
        ];
        final unique = <String>[];
        for (final o in options) {
          if (!unique.contains(o)) unique.add(o);
        }
        if (unique.length < 4) return null;
        final four = unique.take(4).toList();
        final idx = four.indexOf(correct) + 1;
        return _fn29Mc(
          question:
              '그래프의 한 칸이 $step를 나타냅니다. 원점에서 오른쪽 ${cx}칸, $dirY ${cy}칸인 점의 좌표는?',
          answer: idx,
          options: four,
          left:
              '【적용공식】\n'
              '좌표 = 칸 수 × 눈금\n'
              '아래·왼쪽은 음수\n\n'
              '정답: $idx\n한 줄: 칸 수가 곧 좌표는 아니다',
          right:
              '한 칸이 $step이므로 오른쪽 ${cx}칸은 x=$x, $dirY ${cy}칸은 y=$y입니다. '
              '좌표는 ($x, $y)입니다.',
        );
      default:
        final (x, y) = _fn29OffAxis(rng, max: 8);
        return _fn29Key(
          question: '그래프 위의 점이 ($x, $y)이라면 x=$x일 때 y의 값은?',
          answer: '$y',
          left:
              '【적용공식】\n'
              '점 (a, b) → x=a일 때 y=b\n\n'
              '정답 $y\n한 줄: 둘째 수가 그 입력의 출력',
          right:
              '점 ($x, $y)는 x=$x에 대응하는 y값이 $y라는 뜻입니다. '
              '지금은 일차함수 식 전체를 구하지 않습니다.',
        );
    }
  }

  FunctionProblemExtras? _fn30LineExtras(
    GridPoint p1,
    GridPoint p2, {
    required bool showGraph,
    required int dx,
    required int dy,
  }) {
    if (!showGraph || dx == 0) return null;
    final g = dx.abs().gcd(dy.abs());
    var sn = dy ~/ g;
    var sd = dx ~/ g;
    if (sd < 0) {
      sn = -sn;
      sd = -sd;
    }
    final bNum = p1.y * sd - sn * p1.x;
    final yInt = bNum % sd == 0 ? bNum ~/ sd : 0;
    return FunctionProblemExtras(
      kind: FunctionQuizKind.slopeFromGraph,
      slopeNumerator: sn,
      slopeDenominator: sd,
      yIntercept: yInt,
      hintPoint1: p1,
      hintPoint2: p2,
      latticePoints: [p1, p2],
      showGraph: true,
      showDeltaHints: true,
      showLatticeDots: true,
      showPointCoordinates: true,
    );
  }

  MathProblem _fn30Key({
    required String question,
    required String answer,
    required String left,
    required String right,
    FunctionProblemExtras? extras,
  }) {
    return MathProblem(
      question: '$question\n(정수)',
      answer: answer,
      explanation: DualPaneText.encode(left, right),
      symbols: const ['-', '/'],
      functionExtras: extras,
    );
  }

  (GridPoint, GridPoint, int, int) _fn30Segment(
    Random rng, {
    required bool integerSlope,
    int max = 6,
  }) {
    late int x1, y1, dx, dy;
    var n = 0;
    while (true) {
      n++;
      x1 = rng.nextInt(max * 2 + 1) - max;
      y1 = rng.nextInt(max * 2 + 1) - max;
      dx = (rng.nextInt(5) + 1) * (rng.nextBool() ? 1 : -1);
      if (integerSlope) {
        final m = rng.nextInt(5) - 2; // -2..2
        dy = m * dx;
      } else {
        dy = (rng.nextInt(5) + 1) * (rng.nextBool() ? 1 : -1);
        if (dy % dx == 0) dy += dx.isNegative ? -1 : 1;
      }
      final x2 = x1 + dx;
      final y2 = y1 + dy;
      if (x2.abs() <= max && y2.abs() <= max && dx != 0) {
        if (!integerSlope && dy / dx != (dy / dx).roundToDouble()) {
          // keep non-integer
        }
        return (GridPoint(x1, y1), GridPoint(x2, y2), dx, dy);
      }
      if (n > 40) {
        return (const GridPoint(1, 2), const GridPoint(4, 8), 3, 6);
      }
    }
  }

  List<MathProblem> _generateChangeReading(int count) {
    final rng = Random(levelIdSeed('M-FN-30') ^ 0xf30);
    final out = <MathProblem>[];
    final seen = <String>{};
    void add(MathProblem? p) {
      if (p == null || out.length >= count) return;
      if (seen.add(p.question)) out.add(p);
    }

    var guard = 0;
    const graphTypes = [0, 2, 3, 6];
    while (out.length < 5 && out.length < count && guard < 80) {
      guard++;
      add(
        _fn30One(
          rng,
          type: graphTypes[guard % graphTypes.length],
          showGraph: true,
        ),
      );
    }
    var i = 0;
    while (out.length < count && i < count * 50) {
      add(_fn30One(rng, type: i % 10, showGraph: false));
      i++;
    }
    return out;
  }

  MathProblem? _fn30One(
    Random rng, {
    required int type,
    required bool showGraph,
  }) {
    switch (type % 10) {
      case 0:
      case 2:
        final (p1, p2, dx, dy) = _fn30Segment(rng, integerSlope: true);
        final correct = 'Δx=$dx, Δy=$dy';
        final options = <String>[
          'Δx=${dx.abs() - 1}, Δy=$dy',
          correct,
          'Δx=${-dx}, Δy=${-dy}',
          'Δx=$dy, Δy=$dx',
        ];
        final unique = <String>[];
        for (final o in options) {
          if (!unique.contains(o)) unique.add(o);
        }
        if (unique.length < 4) {
          unique.add('Δx=${dx + 1}, Δy=${dy + 1}');
        }
        if (unique.length < 4) return null;
        final four = unique.take(4).toList();
        final idx = four.indexOf(correct) + 1;
        final fromVals = type % 10 == 0;
        return _quadraticMc(
          question: fromVals
              ? 'x가 ${p1.x}에서 ${p2.x}로, y가 ${p1.y}에서 ${p2.y}로 변했습니다. Δx와 Δy는?'
              : 'A(${p1.x}, ${p1.y})에서 B(${p2.x}, ${p2.y})으로 이동할 때 Δx와 Δy는?',
          answer: idx,
          options: four,
          summary:
              '【적용공식】\n'
              'Δx=x₂−x₁, Δy=y₂−y₁\n'
              '나중 − 처음\n\n'
              '정답: $idx\n한 줄: x와 y의 빼는 순서를 같게',
          explanation:
              'Δx=${p2.x}−(${p1.x})=$dx, Δy=${p2.y}−(${p1.y})=$dy입니다. '
              '부호가 바뀐 보기나 Δx와 Δy를 맞바꾼 보기와 구분합니다.',
          extras: _fn30LineExtras(p1, p2, showGraph: showGraph, dx: dx, dy: dy),
        );
      case 1:
        final start = rng.nextInt(9) - 4;
        int end;
        do {
          end = rng.nextInt(9) - 4;
        } while (end == start);
        final d = end - start;
        final askX = rng.nextBool();
        final label = askX ? 'x' : 'y';
        return _fn30Key(
          question: '$label가 $start에서 $end로 변할 때 Δ$label를 구하세요.',
          answer: '$d',
          left:
              '【적용공식】\n'
              '변화량 = 나중 − 처음\n'
              '감소하면 음수\n\n'
              '정답 $d\n한 줄: 칸 수가 아니라 방향 있는 변화',
          right:
              'Δ$label=$end−($start)=$d입니다. '
              '${d < 0 ? "감소하므로 음수입니다." : "증가하므로 양수입니다."} '
              '이동 거리 ${d.abs()}와 변화량 $d를 구분합니다.',
        );
      case 3:
        final (p1, p2, dx, dy) = _fn30Segment(
          rng,
          integerSlope: true,
          max: showGraph ? 5 : 6,
        );
        if (dy % dx != 0) return null;
        final m = dy ~/ dx;
        return _fn30Key(
          question:
              '두 점 (${p1.x},${p1.y}), (${p2.x},${p2.y})을 지나는 직선의 기울기를 구하세요.',
          answer: '$m',
          left:
              '【적용공식】\n'
              'm = (Δy)/(Δx)\n'
              '  = (y의 변화량)/(x의 변화량)\n\n'
              '정답 $m\n한 줄: 먼저 변화량, 그다음 비율',
          right:
              'Δx=${p2.x}−(${p1.x})=$dx, Δy=${p2.y}−(${p1.y})=$dy이므로 '
              'm=$dy/$dx=$m입니다. ${m > 0
                  ? "우상향"
                  : m < 0
                  ? "우하향"
                  : "수평"}입니다.',
          extras: _fn30LineExtras(p1, p2, showGraph: showGraph, dx: dx, dy: dy),
        );
      case 4:
        final (p1, p2, dx, dy) = _fn30Segment(rng, integerSlope: false);
        if (dy % dx == 0) return null;
        final ans = reducedFraction(dy, dx);
        final options = <String>[
          ans,
          reducedFraction(-dy, dx),
          '${dy.abs()}',
          reducedFraction(dx, dy == 0 ? 1 : dy),
        ];
        final unique = <String>[];
        for (final o in options) {
          if (!unique.contains(o)) unique.add(o);
        }
        if (unique.length < 4)
          unique.add(reducedFraction(dy, dx + (dx > 0 ? 1 : -1)));
        if (unique.length < 4 || !unique.contains(ans)) return null;
        final four = unique.take(4).toList();
        final idx = four.indexOf(ans) + 1;
        return _quadraticMc(
          question: '두 점 (${p1.x},${p1.y}), (${p2.x},${p2.y})을 지나는 직선의 기울기는?',
          answer: idx,
          options: four,
          summary:
              '【적용공식】\n'
              'm=(Δy)/(Δx) 기약분수\n\n'
              '정답: $idx\n한 줄: 분모·분자 순서를 바꾸지 않는다',
          explanation: 'Δx=$dx, Δy=$dy이므로 m=$dy/$dx=$ans입니다. 정수로 어림하지 않습니다.',
        );
      case 5:
        return _quadraticMc(
          question: '오른쪽으로 갈수록 내려가는 직선의 기울기에 대한 설명으로 옳은 것은?',
          answer: 3,
          options: const ['항상 0이다', '항상 양수이다', '음수이다', '정할 수 없다'],
          summary:
              '【적용공식】\n'
              '우하향 → m<0\n'
              '우상향 → m>0\n\n'
              '정답: 3\n한 줄: 오른쪽으로 갈 때 y가 줄면 음수',
          explanation: '오른쪽으로 갈수록 y가 감소하므로 Δy가 음수이고 기울기는 음수입니다.',
        );
      case 6:
        final x1 = rng.nextInt(9) - 4;
        int x2;
        do {
          x2 = rng.nextInt(9) - 4;
        } while (x2 == x1);
        final y = rng.nextInt(9) - 4;
        return _fn30Key(
          question: '두 점 ($x1,$y), ($x2,$y)을 지나는 직선의 기울기를 구하세요.',
          answer: '0',
          left:
              '【적용공식】\n'
              'Δy=0 → m=0\n'
              '수평선\n\n'
              '정답 0\n한 줄: y가 변하지 않으면 기울기 0',
          right: 'y의 변화량이 $y−($y)=0이므로 m=0/${x2 - x1}=0입니다. 수평선입니다.',
          extras: showGraph
              ? FunctionProblemExtras(
                  kind: FunctionQuizKind.slopeFromGraph,
                  slopeNumerator: 0,
                  slopeDenominator: 1,
                  yIntercept: y,
                  hintPoint1: GridPoint(x1, y),
                  hintPoint2: GridPoint(x2, y),
                  latticePoints: [GridPoint(x1, y), GridPoint(x2, y)],
                  showGraph: true,
                  showDeltaHints: true,
                  showLatticeDots: true,
                  showPointCoordinates: true,
                )
              : null,
        );
      case 7:
        final x = rng.nextInt(7) - 3;
        int y1, y2;
        do {
          y1 = rng.nextInt(9) - 4;
          y2 = rng.nextInt(9) - 4;
        } while (y1 == y2);
        return _quadraticMc(
          question: '두 점 ($x,$y1), ($x,$y2)을 지나는 직선의 기울기에 대한 설명으로 옳은 것은?',
          answer: 4,
          options: const ['0', '1', '7', '정의되지 않는다'],
          summary:
              '【적용공식】\n'
              'Δx=0 → 0으로 나눔\n'
              '수직선, 기울기 없음\n\n'
              '정답: 4\n한 줄: 세로 직선은 기울기를 정하지 않는다',
          explanation:
              'Δx=$x−($x)=0이므로 Δy/Δx에서 0으로 나누게 됩니다. '
              '기울기는 정의되지 않습니다.',
        );
      case 8:
        final m = (rng.nextInt(4) + 1) * (rng.nextBool() ? 1 : -1);
        final dx = rng.nextInt(4) + 2;
        final dy = m * dx;
        return _fn30Key(
          question: '기울기가 $m인 직선에서 x가 $dx만큼 증가하면 y는 얼마만큼 변하는가?',
          answer: '$dy',
          left:
              '【적용공식】\n'
              'm=Δy/Δx 이므로 Δy=m×Δx\n\n'
              '정답 $dy\n한 줄: 기울기×x의 변화량',
          right: 'm=Δy/Δx=$m이므로 Δy=$m×$dx=$dy입니다. 식 전체 y=mx+b는 아직 구하지 않습니다.',
        );
      default:
        final m = -(rng.nextInt(3) + 1);
        final dx = rng.nextInt(4) + 2;
        final dy = m * dx;
        return _fn30Key(
          question: '기울기가 $m인 직선에서 x가 $dx만큼 증가할 때 y의 변화량은?',
          answer: '$dy',
          left:
              '【적용공식】\n'
              'Δy=m×Δx\n'
              'm<0이면 y는 감소\n\n'
              '정답 $dy\n한 줄: 음의 기울기면 변화량도 음수',
          right: 'Δy=$m×$dx=$dy입니다.',
        );
    }
  }

  /// M-FN-47 Lv2: 정비례 기울기 비교 + 반비례 |a|·가파름 비교
  List<MathProblem> _generateProportionGraphCompare(
    int count, {
    String? typeId,
  }) {
    final rng = Random(levelIdSeed('M-FN-47') ^ 0x2f47);
    final direct = _fn47BuildDirectSlopeBank(rng);
    final inverse = _fn47BuildInverseSteepBank(rng);
    final which = _fn47BuildWhichBank(rng);
    var pool = switch (typeId) {
      'direct_slope' => direct,
      'inverse_steep' => inverse,
      'which' => which,
      _ => [...direct, ...inverse, ...which],
    };
    if (pool.isEmpty) pool = [...direct, ...inverse];
    return _cycleQuadratic(count, 'M-FN-47', pool);
  }

  List<MathProblem> _fn47BuildDirectSlopeBank(Random rng) {
    final out = <MathProblem>[];
    const slopePool = [
      (5, 1),
      (4, 1),
      (3, 1),
      (3, 2),
      (2, 1),
      (2, 3),
      (1, 2),
      (1, 3),
      (1, 4),
      (-1, 2),
      (-1, 1),
      (-2, 1),
      (-3, 2),
      (-4, 1),
      (-5, 2),
    ];
    const asks = [
      _SlopeRankAsk.largest,
      _SlopeRankAsk.smallest,
      _SlopeRankAsk.steepest,
      _SlopeRankAsk.gentlest,
    ];
    var guard = 0;
    while (out.length < 40 && guard < 400) {
      guard++;
      final picked = <(int, int)>[];
      final used = <String>{};
      var inner = 0;
      while (picked.length < 5 && inner < 80) {
        inner++;
        final cand = slopePool[rng.nextInt(slopePool.length)];
        final key = '${cand.$1}/${cand.$2}';
        if (!used.add(key)) continue;
        picked.add(cand);
      }
      if (picked.length < 5) continue;
      final hasPos = picked.any((s) => s.$1.sign == s.$2.sign);
      final hasNeg = picked.any((s) => s.$1.sign != s.$2.sign);
      if (!hasPos || !hasNeg) continue;

      final lines = <GraphLineDescriptor>[
        for (var i = 0; i < 5; i++)
          GraphLineDescriptor(
            index: i + 1,
            slopeNumerator: picked[i].$1,
            slopeDenominator: picked[i].$2,
            yIntercept: 0,
          ),
      ];
      final ask = asks[out.length % asks.length];
      final signed = _sortLinesForSlopeRank(
        lines,
        SlopeRankCriterion.signedRank,
      );
      final byAbs = _sortLinesForSlopeRank(
        lines,
        SlopeRankCriterion.absoluteLargest,
      );
      late GraphLineDescriptor target;
      late String question;
      late String formula;
      late String right;
      switch (ask) {
        case _SlopeRankAsk.largest:
          target = signed.first;
          question = '정비례 y=ax 그래프 ①~⑤ 중 기울기가 가장 큰 것은?';
          formula = '정비례에서 a=기울기. m이 가장 큰 직선을 고른다.';
          right = '원점을 지나는 직선만 비교합니다. 정답: ${graphChoiceMark(target.index)}';
        case _SlopeRankAsk.smallest:
          target = signed.last;
          question = '정비례 y=ax 그래프 ①~⑤ 중 기울기가 가장 작은 것은?';
          formula = '가장 작은 m = 가장 가파른 우하향(큰 음수).';
          right = '정답: ${graphChoiceMark(target.index)}';
        case _SlopeRankAsk.steepest:
          target = byAbs.first;
          question = '정비례 y=ax 그래프 ①~⑤ 중 가장 가파른 것은?';
          formula = '가파름 = |a|. 부호는 보지 않는다.';
          right = '정답: ${graphChoiceMark(target.index)}';
        case _SlopeRankAsk.gentlest:
          target = byAbs.last;
          question = '정비례 y=ax 그래프 ①~⑤ 중 가장 완만한 것은?';
          formula = '완만함 = |a| 최소.';
          right = '정답: ${graphChoiceMark(target.index)}';
        default:
          continue;
      }
      if (!_fn04UniqueTarget(lines, target, ask.criterion)) continue;
      out.add(
        MathProblem(
          question: question,
          answer: '${target.index}',
          explanation: HighGeometryExplanation.build(
            formula: formula,
            steps: const [
              '모두 원점을 지나는 정비례인지 본다',
              '묻는 것이 m인지 |m|인지 본다',
              '그래프에서 방향과 가파름을 비교한다',
            ],
            solutionSteps: right,
            tips: const ['정비례 비교는 b=0인 직선만 쓴다.', '기울기가 크다와 가파르다는 다르다.'],
          ),
          functionExtras: FunctionProblemExtras(
            kind: FunctionQuizKind.slopeRank,
            graphLines: lines,
            slopeRankCriterion: ask.criterion,
          ),
        ),
      );
    }
    return out;
  }

  List<MathProblem> _fn47BuildInverseSteepBank(Random rng) {
    final bank = <MathProblem>[];
    final seen = <String>{};
    void add(MathProblem p) {
      if (seen.add(p.question)) bank.add(p);
    }

    MathProblem mc(String q, String correct, List<String> wrongs, String expl) {
      final opts = _fourOptions(correct, wrongs, rng);
      return _quadraticMc(
        question: q,
        answer: opts.indexOf(correct) + 1,
        options: opts,
        explanation: expl,
      );
    }

    const steepPairs = <(int, int)>[
      (6, 12),
      (8, 24),
      (10, 20),
      (12, 36),
      (6, 18),
      (4, 16),
      (9, 27),
      (5, 15),
      (8, 32),
      (12, 24),
      (3, 15),
      (7, 28),
    ];
    for (final (small, large) in steepPairs) {
      add(
        mc(
          '반비례 y=$small/x 와 y=$large/x (상수 >0) 중\n'
              '축 근처에서 더 가파르게 보이는(|a|가 더 큰) 그래프는?',
          'y=$large/x',
          ['y=$small/x', 'y=${large}x', 'y=${small}x', '둘 다 같다'],
          '반비례 y=a/x 에서 |a|가 클수록 원점에서 더 멀고,\n'
              '좌표축 근처에서 더 가파르게 보입니다.\n'
              '|$large| > |$small| 이므로 y=$large/x',
        ),
      );
      add(
        mc(
          '반비례 y=$small/x 와 y=$large/x 중\n'
              '원점에 더 가까운(|a|가 더 작은) 그래프는?',
          'y=$small/x',
          ['y=$large/x', 'y=${large}x', 'y=${small}x', '판단 불가'],
          '|a|가 작을수록 쌍곡선이 원점에 더 가깝습니다.\n'
              '|$small| < |$large| → y=$small/x',
        ),
      );
      add(
        mc('다음 중 |a|가 가장 큰 반비례는?', 'y=$large/x', [
          'y=$small/x',
          'y=${(small + large) ~/ 2}/x',
          'y=1/x',
          'y=${small}x',
        ], '비교 대상은 상수 a의 절댓값입니다. 정답 y=$large/x'),
      );
    }
    for (final a in [6, 12, 18, 24, 30]) {
      add(
        mc(
          '반비례 y=$a/x 와 y=${-a}/x 의 가파름(|a|)을 비교하면?',
          '같다 (|a|=$a)',
          ['y=$a/x 가 더 가파름', 'y=${-a}/x 가 더 가파름', '비교 불가', '원점 통과만 다름'],
          '가파름은 |a|로 본다. |$a|=|${-a}|=$a 로 같다.\n'
              '부호는 지나는 사분면(1·3 vs 2·4)만 바꾼다.',
        ),
      );
    }
    return bank;
  }

  List<MathProblem> _fn47BuildWhichBank(Random rng) {
    final bank = <MathProblem>[];
    final seen = <String>{};
    void add(MathProblem p) {
      if (seen.add(p.question)) bank.add(p);
    }

    MathProblem mc(String q, String correct, List<String> wrongs, String expl) {
      final opts = _fourOptions(correct, wrongs, rng);
      return _quadraticMc(
        question: q,
        answer: opts.indexOf(correct) + 1,
        options: opts,
        explanation: expl,
      );
    }

    add(
      mc('정비례 그래프 여러 개의 “기울기”를 비교할 때 기준으로 알맞은 것은?', '상수 a (=m)', [
        '|a|만',
        'xy의 곱',
        'y절편 b',
        '사분면',
      ], '정비례 y=ax 에서 a가 곧 기울기입니다.'),
    );
    add(
      mc('반비례 그래프의 가파름을 비교할 때 기준으로 알맞은 것은?', '|a|', [
        'a의 부호만',
        'y/x',
        '기울기 m',
        '원점 통과 여부',
      ], '반비례는 직선이 아니므로 |a|로 가파름·원점 거리를 비교합니다.'),
    );
    add(
      mc('y=2x 와 y=−4x 를 비교할 때 “더 가파른” 쪽은?', 'y=−4x (|a|가 큼)', [
        'y=2x (기울기가 큼)',
        '같다',
        '비교 불가',
        'y절편이 있는 쪽',
      ], '가파름은 |a|. |−4|=4 > 2.'),
    );
    add(
      mc('y=2x 와 y=−4x 를 비교할 때 “기울기가 더 큰” 쪽은?', 'y=2x (m=2 > −4)', [
        'y=−4x',
        '같다',
        '|a|가 큰 쪽',
        '원점 통과만 본다',
      ], '기울기 순위는 m 자체. 2 > −4.'),
    );
    return bank;
  }

  /// M-FN-31 Lv10: 정비례·반비례 구분
  List<MathProblem> _generateVariationIdentify(int count, {String? typeId}) {
    var bank = _buildVariationIdentifyBank();
    if (typeId != null) {
      bank = bank.where((p) => _fn31MatchesType(p, typeId)).toList();
      if (bank.isEmpty) bank = _buildVariationIdentifyBank();
    }
    return _cycleQuadratic(count, 'M-FN-31', bank);
  }

  bool _fn31MatchesType(MathProblem p, String typeId) {
    final q = p.question;
    return switch (typeId) {
      'direct' => q.contains('정비례') && !q.contains('반비례'),
      'inverse' => q.contains('반비례'),
      _ => true,
    };
  }

  List<MathProblem> _buildVariationIdentifyBank() {
    final rng = Random(levelIdSeed('M-FN-31-bank'));
    final bank = <MathProblem>[];
    final seen = <String>{};

    void add(MathProblem p) {
      if (seen.add(p.question)) bank.add(p);
    }

    MathProblem mc(String q, String correct, List<String> wrongs, String expl) {
      final opts = _fourOptions(correct, wrongs, rng);
      return _quadraticMc(
        question: q,
        answer: opts.indexOf(correct) + 1,
        options: opts,
        explanation: expl,
      );
    }

    add(
      _quadraticMc(
        question: 'y가 x에 정비례할 때 성립하는 것은?',
        answer: 1,
        options: const [
          'x가 2배이면 y도 2배',
          'x가 2배이면 y는 1/2배',
          'xy가 일정',
          'y=ax+b (b≠0) 꼴',
        ],
        explanation: '정비례 y=ax: x→kx 이면 y→ky.',
      ),
    );
    add(
      _quadraticMc(
        question: 'y가 x에 반비례할 때 성립하는 것은?',
        answer: 2,
        options: const [
          'x가 2배이면 y도 2배',
          'x가 2배이면 y는 1/2배',
          '원점을 지나는 직선',
          'y=ax (a≠0)',
        ],
        explanation: '반비례: x→2x 이면 y→y/2. 그래프는 쌍곡선.',
      ),
    );
    add(
      _quadraticMc(
        question: '다음 중 그래프가 원점을 지나는 직선인 관계는?',
        answer: 1,
        options: const ['정비례', '반비례', 'y=2x+1', 'y=6/x'],
        explanation: '정비례 y=ax 만 원점 직선.',
      ),
    );
    add(
      _quadraticMc(
        question: '반비례 그래프의 모양으로 알맞은 것은?',
        answer: 2,
        options: const ['원점 지나는 직선', '쌍곡선', '포물선', '원'],
        explanation: 'y=a/x 의 그래프는 쌍곡선.',
      ),
    );
    add(
      _quadraticMc(
        question: 'x=0 일 때 y가 정의되지 않는 관계는?',
        answer: 2,
        options: const ['y=3x', 'y=12/x', 'y=x+1', 'y=2x−5'],
        explanation: 'y=a/x 는 x=0 에서 정의 안 됨.',
      ),
    );
    add(
      _quadraticMc(
        question: '정비례와 반비례의 공통점이 아닌 것은?',
        answer: 3,
        options: const [
          '상수 a 가 관계에 등장한다',
          '함수 관계이다',
          '그래프가 모두 직선이다',
          'x 변화에 따라 y 가 정해진다',
        ],
        explanation: '반비례 그래프는 쌍곡선이라 직선이 아니다.',
      ),
    );

    for (final a in [2, 3, 4, 5, 6, 7, -2, -3, -4, -5]) {
      final aEq = a == -1 ? '-' : '$a';
      add(
        mc('다음 중 정비례 관계인 것은?', 'y=${aEq}x', [
          'y=$a/x',
          'y=x+$a',
          'xy=$a',
          'y=${aEq}x+1',
        ], '정비례는 y=ax (a≠0). y=${aEq}x ✓'),
      );
      add(
        mc('다음 중 정비례가 아닌 것은?', 'y=${aEq}x+${a.abs()}', [
          'y=${aEq}x',
          'y=${2 * a}x',
          '거리=속력×시간(속력 일정)',
          '원가의 ${a.abs()}배인 판매가',
        ], 'y=${aEq}x+${a.abs()} 는 b≠0 이라 정비례가 아닙니다.'),
      );
      add(
        mc('다음 표를 만족하는 관계는?  (x,y)=(1,$a),(2,${2 * a}),(3,${3 * a})', '정비례', [
          '반비례',
          '제곱 비례',
          'y=$a/x',
          '관계 없음',
        ], 'y/x=$a 일정 → 정비례.'),
      );
      add(
        mc('y가 x에 정비례하고 x=1일 때 y=$a이다. 알맞은 식은?', 'y=${aEq}x', [
          'y=$a/x',
          'y=x+$a',
          'xy=$a',
        ], 'a=y/x=$a → y=${aEq}x'),
      );
    }

    for (final k in [6, 8, 10, 12, 15, 16, 18, 20, 24, 30, 36, -6, -12, -18]) {
      add(
        mc('다음 중 반비례 관계인 것은?', 'y=$k/x', [
          'y=${k}x',
          'y=x${k > 0 ? '+' : ''}$k',
          'y=${k}x+1',
        ], '반비례: y=a/x 또는 xy=a. y=$k/x ✓'),
      );
      add(
        mc('xy=$k 로 나타낼 수 있는 관계는?', '반비례', [
          '정비례',
          '제곱 비례',
          '일차(정비례 아님)',
        ], 'xy=a ⟺ y=a/x 반비례.'),
      );
      add(
        mc('y=$k/x 과 같은 관계인 것은?', 'xy=$k', [
          'y=${k}x',
          'y=x+$k',
          'y=${k}x²',
        ], 'y=$k/x ⟺ xy=$k.'),
      );
      final xs = <int>[
        1,
        2,
        3,
        4,
      ].where((x) => k % x == 0 && k ~/ x != 0).toList();
      if (xs.length >= 3) {
        final pts = xs.take(3).map((x) => '($x,${k ~/ x})').join(',');
        add(
          mc('다음 표를 만족하는 관계는?  (x,y)=$pts', '반비례', [
            '정비례',
            '제곱 비례',
            'y=x+$k',
          ], 'xy=$k 일정 → 반비례.'),
        );
      }
    }

    for (final a in [-12, -8, -6, 6, 8, 12, 18, 24]) {
      add(
        mc('다음 중 반비례 관계의 식은?', 'y=$a/x', [
          'y=${a}x',
          'y=x/${a.abs()}',
          'y=${a}x-1',
        ], 'y=$a/x 는 반비례. y=x/n 꼴은 정비례입니다.'),
      );
    }

    return bank;
  }

  /// M-FN-32 표시 Lv11: 반비례 그래프 (고유 문항 대량·순환)
  List<MathProblem> _generateInverseVariation(int count, {String? typeId}) {
    var bank = _buildInverseVariationBank();
    if (typeId != null) {
      bank = bank.where((p) => _fn32MatchesType(p, typeId)).toList();
      if (bank.isEmpty) bank = _buildInverseVariationBank();
    }
    return _cycleQuadratic(count, 'M-FN-32', bank);
  }

  /// eq: 식·함숫값 / graph: 점·사분면·점근선
  bool _fn32MatchesType(MathProblem p, String typeId) {
    final q = p.question;
    return switch (typeId) {
      'eq' =>
        (q.contains('식') ||
                q.contains('a의 값') ||
                q.contains('y의 값') ||
                q.contains('x의 값')) &&
            !q.contains('가파') &&
            !q.contains('|a|'),
      'graph' =>
        (q.contains('그래프') || q.contains('사분면') || q.contains('점')) &&
            !q.contains('가파') &&
            !q.contains('|a|'),
      _ => true,
    };
  }

  /// 결정적 대량 은행 (고정 시드 셔플로 세션마다 같은 풀, 풀 크기 ↑)
  List<MathProblem> _buildInverseVariationBank() {
    final rng = Random(levelIdSeed('M-FN-32-bank'));
    final bank = <MathProblem>[];
    final seen = <String>{};

    void add(MathProblem p) {
      if (seen.add(p.question)) bank.add(p);
    }

    MathProblem mc(String q, String correct, List<String> wrongs, String expl) {
      final opts = _fourOptions(correct, wrongs, rng);
      return _quadraticMc(
        question: q,
        answer: opts.indexOf(correct) + 1,
        options: opts,
        explanation: expl,
      );
    }

    // (x, y, a=xy) 정수 쌍
    const triples = <(int, int, int)>[
      (1, 6, 6),
      (2, 3, 6),
      (3, 2, 6),
      (1, 8, 8),
      (2, 4, 8),
      (4, 2, 8),
      (1, 12, 12),
      (2, 6, 12),
      (3, 4, 12),
      (4, 3, 12),
      (6, 2, 12),
      (1, 16, 16),
      (2, 8, 16),
      (4, 4, 16),
      (8, 2, 16),
      (1, 18, 18),
      (2, 9, 18),
      (3, 6, 18),
      (6, 3, 18),
      (9, 2, 18),
      (1, 20, 20),
      (2, 10, 20),
      (4, 5, 20),
      (5, 4, 20),
      (10, 2, 20),
      (1, 24, 24),
      (2, 12, 24),
      (3, 8, 24),
      (4, 6, 24),
      (6, 4, 24),
      (8, 3, 24),
      (12, 2, 24),
      (1, 30, 30),
      (2, 15, 30),
      (3, 10, 30),
      (5, 6, 30),
      (6, 5, 30),
      (10, 3, 30),
      (15, 2, 30),
      (1, 36, 36),
      (2, 18, 36),
      (3, 12, 36),
      (4, 9, 36),
      (6, 6, 36),
      (9, 4, 36),
      (12, 3, 36),
      (18, 2, 36),
      (2, 5, 10),
      (5, 2, 10),
      (1, 10, 10),
      (5, 3, 15),
      (3, 5, 15),
      (1, 15, 15),
      (4, 8, 32),
      (8, 4, 32),
      (2, 16, 32),
    ];

    for (final (x, y, a) in triples) {
      add(
        mc('반비례 y=a/x 의 그래프가 점 ($x, $y)를 지날 때 a의 값은?', '$a', [
          '$x',
          '$y',
          '${a + x}',
          '${x + y}',
          '${a - y}',
        ], 'a = x·y = $x×$y = $a\n식: y=$a/x'),
      );
      add(
        mc('반비례 y=$a/x 에서 x=$x 일 때 y의 값은?', '$y', [
          '${y + 1}',
          '${y + 2}',
          '$x',
          '$a',
          '${a - x}',
        ], 'y = $a/$x = $y\n검산: $x×$y=$a'),
      );
      add(
        mc('반비례 y=$a/x 에서 y=$y 일 때 x의 값은?', '$x', [
          '${x + 1}',
          '$y',
          '$a',
          '${a - y}',
          '${x + y}',
        ], 'x = $a/y = $a/$y = $x'),
      );
      add(
        mc('점 ($x, $y)를 지나고 y가 x에 반비례할 때 알맞은 식은?', 'y=$a/x', [
          'y=${a}x',
          'y=x+$a',
          'y=$a/x+$y',
          'xy=${a + 1}',
        ], 'a=x·y=$a → y=$a/x'),
      );
      // 그래프 위 점
      final offY = y + 1;
      add(
        mc('반비례 y=$a/x 의 그래프 위에 있는 점은?', '($x, $y)', [
          '($x, $offY)',
          '(${x + 1}, $y)',
          // xy=a에서는 (x,y)를 바꾼 (y,x)도 같은 그래프 위에 있다.
          // 따라서 두 번째 정답이 생기지 않도록 곱이 a가 아닌 점을 쓴다.
          '(${x + 2}, ${y + 1})',
          '(${x + 1}, ${y + 1})',
        ], '점 (p,q) 위 ⇔ p·q=a. $x×$y=$a ✓'),
      );
      if (y % 2 == 0 && a % (2 * x) == 0) {
        final yHalf = y ~/ 2;
        add(
          mc(
            '반비례 y=$a/x 에서 x=$x 일 때 y=$y 이다.\n'
                'x가 2배가 되면 y는?',
            '$yHalf',
            ['${y * 2}', '$y', '${yHalf + 1}', '$a'],
            '반비례: x 2배 → y 1/2배. $y→$yHalf',
          ),
        );
      }
    }

    // 사분면 (a 여러 값)
    for (final a in [6, 12, 18, 24, 30, 36]) {
      add(
        mc('반비례 y=$a/x (a>0) 의 그래프가 지나는 사분면은?', '제1·3사분면', [
          '제2·4사분면',
          '제1·2사분면',
          '제3·4사분면',
          '제1·4사분면',
        ], 'a>0 ⇒ xy>0 ⇒ 제1·3사분면'),
      );
    }
    for (final a in [-6, -12, -18, -24, -30]) {
      add(
        mc('반비례 y=$a/x 의 그래프가 지나는 사분면은?', '제2·4사분면', [
          '제1·3사분면',
          '제1·2사분면',
          '제3·4사분면',
          '제2·3사분면',
        ], 'a=$a<0 ⇒ xy<0 ⇒ 제2·4사분면'),
      );
    }

    // 성질·개념
    add(
      mc('반비례 y=a/x 에서 항상 성립하는 것은?', 'x·y = a (일정)', [
        'x+y = a',
        'y/x = a',
        'y−x = a',
        'x/y = a',
      ], '정의: y=a/x ⇔ xy=a'),
    );
    add(
      mc('반비례 그래프가 축(좌표축)과 만나는가?', '만나지 않는다 (점근선)', [
        '원점에서 만난다',
        'x축과만 만난다',
        'y축과만 만난다',
        '두 축 모두 지난다',
      ], 'x→0 또는 y→0 으로 다가가지만 축과 만나지 않음'),
    );
    add(
      mc('y=24/x 와 같은 뜻의 식은?', 'xy=24', [
        'y=24x',
        'x+y=24',
        'y=x/24',
        'y=24x²',
      ], 'y=24/x ⇔ xy=24'),
    );

    return bank;
  }

  /// 정답 + 오답 → 중복 없는 4지 (정답 위치 랜덤)
  List<String> _fourOptions(
    String correct,
    List<String> distractors,
    Random rng,
  ) {
    final pool = <String>{correct};
    for (final d in distractors) {
      final t = d.trim();
      if (t.isNotEmpty && t != correct) pool.add(t);
      if (pool.length >= 4) break;
    }
    var n = 1;
    final base = int.tryParse(correct) ?? 0;
    while (pool.length < 4) {
      pool.add('${base + n + 3}');
      n++;
    }
    final list = pool.take(4).toList()..shuffle(rng);
    if (!list.contains(correct)) {
      list[rng.nextInt(list.length)] = correct;
    }
    return list;
  }

  List<MathProblem> _generateLinearModelEquation(int count) {
    final rng = Random(levelIdSeed('M-FN-33'));
    final problems = <MathProblem>[];
    final seen = <String>{};

    // 다양한 실생활 모델링 상황
    final scenarios = [
      {
        'name': '요금',
        'intercept': [1000, 1500, 2000, 2500],
        'slope': [200, 300, 500, 800],
        'x': '분',
        'y': '원',
      },
      {
        'name': '물의 양',
        'intercept': [5, 10, 15],
        'slope': [2, 3, 4, 5],
        'x': '분',
        'y': 'L',
      },
      {
        'name': '거리',
        'intercept': [10, 20],
        'slope': [40, 50, 60, 70, 80],
        'x': '시간',
        'y': 'km',
      },
      {
        'name': '온도',
        'intercept': [10, 15, 20, 25],
        'slope': [1, 2, 3, -1, -2],
        'x': '시간',
        'y': '℃',
      },
      {
        'name': '판매량',
        'intercept': [50, 80, 100],
        'slope': [5, 8, 10, 12],
        'x': '일',
        'y': '개',
      },
    ];

    int attempts = 0;
    while (problems.length < count && attempts < count * 25) {
      attempts++;
      final sc = scenarios[rng.nextInt(scenarios.length)];
      final intercept =
          (sc['intercept'] as List)[rng.nextInt(
                (sc['intercept'] as List).length,
              )]
              as int;
      final slope =
          (sc['slope'] as List)[rng.nextInt((sc['slope'] as List).length)]
              as int;
      final xUnit = sc['x'];
      final yUnit = sc['y'];
      final name = sc['name'];
      final changeVerb = slope >= 0 ? '증가' : '감소';
      final changeAmt = slope.abs();

      final qType = rng.nextInt(3);
      MathProblem? p;

      if (qType == 0) {
        p = _quadraticMc(
          question:
              '$name이 처음 ${intercept}$yUnit이고, 1$xUnit마다 ${changeAmt}$yUnit씩 $changeVerb합니다. '
              'x$xUnit 후의 $name y를 나타낸 식은?',
          answer: 1,
          options: [
            'y=${slope}x+$intercept',
            'y=${intercept}x+$slope',
            'y=${slope + intercept}x',
            'y=$slope/x+$intercept',
          ],
          explanation:
              '【일차함수 모델링】 처음 값 b=$intercept, 1$xUnit당 변화량 m=$slope.\n'
              '식은 y = ${slope}x+$intercept 입니다. (x=0일 때 y=$intercept)',
        );
      } else if (qType == 1) {
        p = _quadraticMc(
          question:
              '$name y=${slope}x+$intercept에서, 처음 $name은 얼마이고, 1$xUnit마다 몇 $yUnit씩 변하나요?',
          answer: 2,
          options: [
            '처음 $slope, 매 ${xUnit}당 $intercept',
            '처음 $intercept, 매 ${xUnit}당 $slope',
            '처음 $intercept, 매 ${xUnit}당 ${slope + 1}',
            '처음 ${intercept + 2}, 매 ${xUnit}당 $slope',
          ],
          explanation:
              '【원리】 y = mx + b 에서 b는 처음 값, m은 1$xUnit당 변화량입니다.\n'
              '처음 $intercept, 매 ${xUnit}당 $slope.',
        );
      } else {
        p = _quadraticMc(
          question:
              '$name이 처음 ${intercept}$yUnit이고, 매 ${xUnit}당 ${changeAmt}$yUnit씩 $changeVerb합니다. '
              'x$xUnit 후의 양을 나타내는 식은?',
          answer: 2,
          options: [
            'y=$intercept x + $slope',
            'y=${slope}x + $intercept',
            'y=${slope + intercept}x',
            'y=${slope}x - $intercept',
          ],
          explanation:
              '【모델링】 초기값 b=$intercept, 변화율 m=$slope.\n'
              'y = ${slope}x + $intercept',
        );
      }

      if (seen.add(p.question)) problems.add(p);
    }
    return problems;
  }

  List<MathProblem> _generateLinearModelValue(int count) {
    final rng = Random(levelIdSeed('M-FN-34'));
    final problems = <MathProblem>[];
    final seen = <String>{};

    final scenarios = [
      {
        'name': '요금',
        'slope': [200, 300, 500, 800],
        'intercept': [1000, 1500, 2000],
      },
      {
        'name': '거리',
        'slope': [40, 50, 60, 70],
        'intercept': [0, 10, 20],
      },
      {
        'name': '물의 양',
        'slope': [2, 3, 4, 5],
        'intercept': [5, 10, 15],
      },
      {
        'name': '온도',
        'slope': [1, 2, 3],
        'intercept': [15, 20, 25],
      },
    ];

    int attempts = 0;
    while (problems.length < count && attempts < count * 25) {
      attempts++;
      final sc = scenarios[rng.nextInt(scenarios.length)];
      final slope =
          (sc['slope'] as List)[rng.nextInt((sc['slope'] as List).length)];
      final intercept =
          (sc['intercept'] as List)[rng.nextInt(
            (sc['intercept'] as List).length,
          )];
      final x = rng.nextInt(8) + 2;

      final y = slope * x + intercept;

      final p = _quadraticMc(
        question: '${sc['name']}가 y=${slope}x+$intercept일 때, x=$x일 때의 값은?',
        answer: 1,
        options: [
          '$y',
          '${y + rng.nextInt(5) + 3}',
          '${y - rng.nextInt(4) - 2}',
          '${intercept + slope * (x + 1)}',
        ],
        explanation:
            '【원리】 일차함수 y = m x + b 는 x 값에 따라 y가 일정 비율로 변하는 관계를 나타냅니다.\n'
            '주어진 식 y=${slope}x + $intercept 에 x=$x 를 대입:\n'
            'y = ${slope} × $x + $intercept = $y\n'
            '이는 x가 1 증가할 때마다 y가 $slope 만큼 변한다는 의미입니다. (검증: x=$x+1 → y=$y + $slope)',
      );

      if (seen.add(p.question)) problems.add(p);
    }
    return problems;
  }

  List<MathProblem> _generateIntersectionSystem(int count) {
    final rng = Random(levelIdSeed('M-FN-35'));
    final problems = <MathProblem>[];
    final seen = <String>{};

    for (int i = 0; i < count * 4 && problems.length < count; i++) {
      // y = ax + b 와 y = cx + d 형태
      final a = rng.nextInt(5) + 1;
      final b = rng.nextInt(9) - 4;
      final c = rng.nextInt(5) + 1;
      if (a == c) continue; // 평행 방지

      final d = rng.nextInt(9) - 4;

      // 교점 계산: ax + b = cx + d → x = (d - b) / (a - c)
      final dx = d - b;
      final ac = a - c;
      if (dx % ac != 0) continue;

      final x = dx ~/ ac;
      final y = a * x + b;

      final p = _quadraticMc(
        question:
            '두 일차함수 y=${a}x${_signedConstant(b)}, y=${c}x${_signedConstant(d)}의 교점은?',
        answer: 2,
        options: [
          '(${x + 1}, ${y + 2})',
          '($x, $y)',
          '(${x - 1}, ${y - 1})',
          '(${x + 2}, $y)',
        ],
        explanation:
            '【원리】 두 일차함수의 교점은 두 식이 동시에 만족하는 (x,y) 입니다.\n'
            'y = ${a}x + $b 와 y = ${c}x + $d 를 연립:\n'
            '${a}x + $b = ${c}x + $d → (${a}-${c})x = $d - $b → x = $x\n'
            'y = ${a}×$x + $b = $y\n'
            '교점은 두 그래프가 만나는 점으로, 연립방정식의 해입니다. (일차함수 그래프는 직선이므로 최대 1 교점)',
      );

      if (seen.add(p.question)) problems.add(p);
    }
    return problems;
  }

  List<MathProblem> _generateLinearContextInterpret(int count) {
    final rng = Random(levelIdSeed('M-FN-36-context'));
    final problems = <MathProblem>[];
    final seen = <String>{};

    // 다양한 실생활 상황 템플릿 (그래프 상황 해석)
    final scenarios = [
      // 거리/이동 관련
      _LinearScenario(
        name: '거리',
        slopeMeanings: ['속도', '1시간당 이동 거리', '기울기 = 속도'],
        interceptMeanings: ['출발 전 거리', '초기 위치'],
        unit: 'km',
        xUnit: '시간(h)',
        yUnit: '거리(km)',
      ),
      // 요금 관련
      _LinearScenario(
        name: '요금',
        slopeMeanings: ['1개당 요금', '시간당 요금', '기본 단가'],
        interceptMeanings: ['기본요금', '가입비', '초기 비용'],
        unit: '원',
        xUnit: '개수 또는 시간',
        yUnit: '요금(원)',
      ),
      // 온도 변화
      _LinearScenario(
        name: '온도',
        slopeMeanings: ['시간당 온도 상승/하강', '기울기 = 온도 변화율'],
        interceptMeanings: ['시작 온도', '초기 온도'],
        unit: '°C',
        xUnit: '시간(h)',
        yUnit: '온도(°C)',
      ),
      // 물 채우기
      _LinearScenario(
        name: '물 양',
        slopeMeanings: ['1분당 채워지는 물의 양', '유입 속도'],
        interceptMeanings: ['처음 물의 양', '초기 수위'],
        unit: 'L',
        xUnit: '시간(분)',
        yUnit: '물 양(L)',
      ),
      // 인구/판매량 (선형 근사)
      _LinearScenario(
        name: '판매량',
        slopeMeanings: ['1일당 판매 증가량', '평균 판매 속도'],
        interceptMeanings: ['시작 판매량', '초기 재고'],
        unit: '개',
        xUnit: '일수',
        yUnit: '판매량(개)',
      ),
    ];

    int attempts = 0;
    while (problems.length < count && attempts < count * 30) {
      attempts++;
      final scenario = scenarios[rng.nextInt(scenarios.length)];
      final slope = (rng.nextInt(8) + 2) * (rng.nextBool() ? 1 : -1); // ±2 ~ ±9
      final intercept = rng.nextInt(21) + 5; // 5 ~ 25
      if (slope < 0 && (scenario.name == '요금' || scenario.name == '판매량')) {
        continue;
      }

      final slopeMeaning =
          scenario.slopeMeanings[rng.nextInt(scenario.slopeMeanings.length)];
      final interceptMeaning = scenario
          .interceptMeanings[rng.nextInt(scenario.interceptMeanings.length)];

      final questionType = rng.nextInt(5);

      MathProblem? problem;

      switch (questionType) {
        case 0: // 기울기 의미
          problem = _quadraticMc(
            question:
                '${scenario.name} y=${slope}x+$intercept에서 기울기 $slope이 뜻하는 것은?',
            answer: 1,
            options: [slopeMeaning, interceptMeaning, 'x가 0일 때의 값', '최대값'],
            explanation:
                '【기본 원리】 일차함수 y = m x + b 에서 기울기 m 은 x가 1 증가할 때 y가 변하는 "변화율" 또는 "단위당 증가량"을 의미합니다.\n'
                '여기서 m=$slope 는 ${slopeMeaning}을 나타냅니다. (양수: 증가, 음수: 감소, |m| 클수록 변화 빠름)\n'
                '그래프에서 기울기가 클수록 더 가파른 직선이 됩니다.',
          );
          break;

        case 1: // y절편 의미
          problem = _quadraticMc(
            question:
                '${scenario.name} y=${slope}x+$intercept에서 $intercept이 뜻하는 것은?',
            answer: 2,
            options: [
              slopeMeaning,
              interceptMeaning,
              '1시간(또는 1개)당 변화량',
              '그래프의 기울기',
            ],
            explanation:
                '【기본 원리】 y절편 b 는 x=0 (시작 시점)일 때의 y값으로, "초기값" 또는 "기본값"을 의미합니다.\n'
                '여기서 $intercept 은 ${interceptMeaning}을 나타냅니다.\n'
                '전체 식 y = m x + b 는 "초기 $intercept 에서 시작해 m 만큼씩 변한다"는 모델입니다.',
          );
          break;

        case 2: // 특정 시점 값 예측
          final x = rng.nextInt(6) + 2;
          final y = slope * x + intercept;
          problem = _quadraticMc(
            question:
                '${scenario.name} y=${slope}x+$intercept일 때, x=$x일 때의 ${scenario.name}는?',
            answer: 1,
            options: [
              '$y${scenario.unit}',
              '${y + 5}${scenario.unit}',
              '${y - 3}${scenario.unit}',
              '${intercept + slope * (x + 1)}${scenario.unit}',
            ],
            explanation:
                '【원리】 일차함수 y = m x + b 는 x에 따라 선형적으로 변하는 관계를 나타냅니다.\n'
                '주어진 y = ${slope}x + $intercept 에 x = $x 를 대입:\n'
                'y = ${slope} × $x + $intercept = $y${scenario.unit}\n'
                '이는 x가 0일 때 y=$intercept${scenario.unit} (시작값)이고, x가 1 증가할 때마다 y가 $slope${scenario.unit}씩 변한다는 의미입니다.',
          );
          break;

        case 3: // 언제 특정 값이 되는지 (정수해만)
          final xNeeded = rng.nextInt(8) + 2;
          final target = slope * xNeeded + intercept;
          if (xNeeded > 0 && xNeeded < 20) {
            problem = _quadraticMc(
              question:
                  '${scenario.name} y=${slope}x+$intercept일 때, ${scenario.name}이(가) ${target}${scenario.unit}이 되는 x값은?',
              answer: 3,
              options: [
                '${xNeeded - 2}',
                '${xNeeded + 1}',
                '$xNeeded',
                '${xNeeded + 3}',
              ],
              explanation:
                  '【원리】 y = ${slope}x + $intercept 에서 특정 y=$target 이 되는 x를 구하는 것은\n'
                  '역으로 푸는 것입니다: $target = ${slope}x + $intercept → ${slope}x = $target - $intercept → x = ($target - $intercept) / ${slope} ≈ $xNeeded\n'
                  '이는 "언제 특정 값에 도달하는지" 예측하는 실용적 활용입니다. (일차함수의 비례성 이용)',
            );
          }
          break;

        case 4: // 기울기 비교 (의미)
          final otherSlope =
              slope + (rng.nextInt(3) + 2) * (rng.nextBool() ? 1 : -1);
          problem = _quadraticMc(
            question:
                '두 ${scenario.name} y=${slope}x+$intercept와 y=${otherSlope}x+${intercept + 3} 중 기울기가 더 큰 것은?',
            answer: slope > otherSlope ? 1 : 2,
            options: [
              'y=${slope}x+$intercept (기울기 $slope)',
              'y=${otherSlope}x+${intercept + 3} (기울기 $otherSlope)',
              '둘의 기울기가 같다',
              '비교할 수 없다',
            ],
            explanation:
                '【비교 원리】 “기울기가 더 크다”는 부호를 포함한 수 비교입니다.\n'
                '$slope 와 $otherSlope 를 수직선에서 비교하면 '
                '${slope > otherSlope ? '$slope > $otherSlope' : '$otherSlope > $slope'} 이므로 '
                '${slope > otherSlope ? '첫 번째' : '두 번째'} 식의 기울기가 더 큽니다.\n'
                '(가파름은 |m|으로 비교합니다. 이 문항은 부호 있는 크기입니다.)',
          );
          break;
      }

      if (problem != null && seen.add(problem.question)) {
        problems.add(problem);
      }
    }

    return problems;
  }

  /// M-FN-37 종합: 앞 레벨 개념·활용을 섞어 출제
  List<MathProblem> _generateLinearReview(int count) {
    final rng = Random(levelIdSeed('M-FN-37'));
    final pool = <MathProblem>[
      ..._proportionRelationConceptBank(),
      ..._generateLinearIdentify(10),
      ..._generateVariationIdentify(10),
      ..._generateLinearModelEquation(10),
      ..._generateLinearModelValue(10),
      ..._generateIntersectionSystem(10),
      ..._generateLinearContextInterpret(10),
    ]..shuffle(rng);
    if (pool.isEmpty) return const [];
    return [for (var i = 0; i < count; i++) pool[i % pool.length]];
  }

  /// 이차함수 참고 그래프 extras (일반형 y=ax²+bx+c) — 객관식 오른 탭
  FunctionProblemExtras _quadraticRefExtras({
    required int a,
    int b = 0,
    int c = 0,
    bool showVertex = false,
    GridPoint? point,
  }) {
    return FunctionProblemExtras(
      kind: FunctionQuizKind.quadraticGraphChoice,
      parabolas: [
        ParabolaDescriptor(
          index: 1,
          aNumerator: a,
          aDenominator: 1,
          b: b,
          c: c,
          showVertex: showVertex,
        ),
      ],
      graphPoint1: point,
      showPointCoordinates: point != null,
    );
  }

  /// 꼭짓점형 y=a(x-p)²+q → 일반형 계수로 변환해 표시
  FunctionProblemExtras _quadraticVertexExtras({
    required int a,
    required int p,
    required int q,
    bool showVertex = false,
    GridPoint? point,
  }) {
    return _quadraticRefExtras(
      a: a,
      b: -2 * a * p,
      c: a * p * p + q,
      showVertex: showVertex,
      point: point,
    );
  }

  String _formatQuadraticEquation(int a, int b) {
    final aPart = a == 1
        ? 'x²'
        : a == -1
        ? '-x²'
        : '${a}x²';
    final bPart = b == 0
        ? ''
        : b > 0
        ? '+${b}x'
        : '${b}x';
    return '$aPart$bPart';
  }

  int _discriminant(int a, int b, int c) => b * b - 4 * a * c;

  String _discriminantRelation(int d) {
    if (d > 0) return 'x축과 서로 다른 두 점에서 만납니다';
    if (d == 0) return 'x축에 한 점에서 접합니다';
    return 'x축과 만나지 않습니다';
  }

  /// 판별식 해설 — 요점/상세 탭·2단 레이아웃용
  String _discriminantDualExplanation({
    required int a,
    required int b,
    required int c,
    required int d,
    required String conclusion,
    String detailExtra = '',
  }) {
    final eq = _formatStandardQuadratic(a, b, c);
    final relation = _discriminantRelation(d);
    final formula =
        '판별식 D = b² − 4ac\n'
        'D > 0 : 서로 다른 두 교점\n'
        'D = 0 : 접함(중근)\n'
        'D < 0 : 교점 없음';
    final left =
        '【적용공식】\n'
        '$formula\n'
        '이 문제: D=$d → $conclusion';
    final right =
        '【상세 해설】 단계적으로 해결하기\n'
        '[적용공식]\n'
        '$formula\n\n'
        '【이 문제 풀이】\n'
        '① 이차함수 $eq 에서 a=$a, b=$b, c=$c 를 적습니다.\n'
        '② D=b²−4ac=${b * b}−4×$a×$c=$d 을 계산합니다.\n'
        '③ $relation.\n'
        '④ 결론: $conclusion.\n'
        '${detailExtra.isEmpty ? '' : '⑤ $detailExtra\n'}'
        '\n'
        '【주의사항&팁】\n'
        '① x축과의 교점 개수 = 이차방정식 ax²+bx+c=0 의 실근 개수입니다.\n'
        '② 그래프 탭에서 꼭짓점·x절편 위치로 검산할 수 있습니다.\n'
        '※ 판별식은 “근의 개수”를 알려 주는 식입니다.';
    return '<<<LEFT>>>\n$left\n<<<RIGHT>>>\n$right';
  }

  String _formatStandardQuadratic(int a, int b, int c) {
    final aPart = a == 1
        ? 'x²'
        : a == -1
        ? '-x²'
        : '${a}x²';
    final bPart = b == 0
        ? ''
        : b > 0
        ? '+${b == 1 ? '' : b}x'
        : '-${b == -1 ? '' : b.abs()}x';
    return 'y=$aPart$bPart${_formatSignedConstant(c)}';
  }

  String _formatQuadraticWithK(int a, int b) {
    final withoutY = _formatStandardQuadratic(a, b, 0).substring(2);
    return 'y=$withoutY+k';
  }

  String _formatAx2C(int a, int c) {
    final aPart = a == 1
        ? 'x²'
        : a == -1
        ? '-x²'
        : '${a}x²';
    return 'y=$aPart${_formatSignedConstant(c)}';
  }

  String _formatAParenXP2(int a, int p) {
    final aPart = switch (a) {
      1 => '',
      -1 => '-',
      _ => '$a',
    };
    final inside = p >= 0 ? 'x-$p' : 'x+${p.abs()}';
    return 'y=$aPart($inside)²';
  }

  String _formatSignedConstant(int c) {
    if (c == 0) return '';
    return c > 0 ? '+$c' : '$c';
  }

  int _indexOfMax(
    List<ParabolaDescriptor> items,
    double Function(ParabolaDescriptor) value,
  ) {
    var best = 0;
    for (var i = 1; i < items.length; i++) {
      if (value(items[i]) > value(items[best])) best = i;
    }
    return best + 1;
  }

  int _indexOfMin(
    List<ParabolaDescriptor> items,
    double Function(ParabolaDescriptor) value,
  ) {
    var best = 0;
    for (var i = 1; i < items.length; i++) {
      if (value(items[i]) < value(items[best])) best = i;
    }
    return best + 1;
  }

  int levelIdSeed(String id) => id.codeUnits.fold(0, (a, b) => a + b);
}

enum _SlopeRankAsk {
  largest,
  smallest,
  nthLargest,
  nthSmallest,
  absLargest,
  absSmallest,
  steepest,
  gentlest,
  closestToX,
  closestToY,
  closestToPosY,
  closestToNegY,
}

extension on _SlopeRankAsk {
  SlopeRankCriterion get criterion {
    switch (this) {
      case _SlopeRankAsk.largest:
      case _SlopeRankAsk.smallest:
      case _SlopeRankAsk.nthLargest:
      case _SlopeRankAsk.nthSmallest:
      case _SlopeRankAsk.closestToPosY:
      case _SlopeRankAsk.closestToNegY:
        return SlopeRankCriterion.signedRank;
      case _SlopeRankAsk.absLargest:
      case _SlopeRankAsk.steepest:
      case _SlopeRankAsk.closestToY:
        return SlopeRankCriterion.absoluteLargest;
      case _SlopeRankAsk.absSmallest:
      case _SlopeRankAsk.gentlest:
      case _SlopeRankAsk.closestToX:
        return SlopeRankCriterion.closestToXAxis;
    }
  }
}

class _FunctionTypeScenario {
  const _FunctionTypeScenario(
    this.equation,
    this.kind,
    this.isQuadratic,
    this.note,
  );

  final String equation;
  final String kind;
  final bool isQuadratic;
  final String note;
}

// 그래프 상황 해석 (M-FN-36)용 내부 모델
class _LinearScenario {
  final String name;
  final List<String> slopeMeanings;
  final List<String> interceptMeanings;
  final String unit;
  final String xUnit;
  final String yUnit;

  _LinearScenario({
    required this.name,
    required this.slopeMeanings,
    required this.interceptMeanings,
    required this.unit,
    required this.xUnit,
    required this.yUnit,
  });
}
