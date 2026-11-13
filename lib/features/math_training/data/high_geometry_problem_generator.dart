import 'dart:math';

import 'package:morpheusmath/features/math_training/data/high_geometry_explanation.dart';
import 'package:morpheusmath/features/math_training/data/high_trig_explanation.dart';
import 'package:morpheusmath/features/math_training/data/high_analytic_geometry_banks.dart';
import 'package:morpheusmath/features/math_training/data/high_trig_banks.dart';
import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_utils.dart';

class HighGeometryProblemGenerator {
  HighGeometryProblemGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;

  /// 이해용(scaffold) 도형: 세션 **앞 N문항만** 표시.
  /// 이후에는 도형 없이 스스로 좌표·그림을 그리며 풀도록 함.
  static const int scaffoldDiagramProblemCount = 5;

  List<MathProblem> generate(String levelId, int count) {
    late final List<MathProblem> raw;
    if (levelId == 'H-GEO-49') {
      // intercept before banks.handles: keep labeled pool + combinatorial extra
      final pool = _circleTangentSlopeMPool();
      final extra = HighAnalyticGeometryBanks.generate(levelId, count, _random);
      final seen = <String>{for (final p in pool) p.question};
      final merged = [...pool];
      for (final p in extra) {
        if (seen.add(p.question)) merged.add(p);
      }
      raw = _cyclePool(count, levelId, merged);
    } else if (levelId == 'H-GEO-03') {
      // π 각 풀(생성기)과 도 단위 예시(뱅크)를 합친다. 뱅크만 쓰면 고유 문항이
      // 31개뿐이라 40문항 세트를 못 채우고 π 각 문항이 빠진다.
      final pool = _triangleAreaSinPool();
      final seen = <String>{for (final p in pool) p.question};
      for (final p in HighTrigBanks.generate(levelId, 40, _random)) {
        if (seen.add(p.question)) pool.add(p);
      }
      raw = _cyclePool(count, levelId, pool);
    } else if (HighTrigBanks.handles(levelId)) {
      raw = HighTrigBanks.generate(levelId, count, _random);
    } else if (levelId == 'H-GEO-34') {
      // 무게중심 좌표 객관식 풀은 전체 좌표·보기·도형 메타데이터를
      // 함께 보장하는 전용 생성기를 사용한다.
      raw = _cyclePool(count, levelId, _centroidCoordBasicPool());
    } else if (levelId == 'H-GEO-35') {
      raw = _cyclePool(count, levelId, _centroidCoordAppPool());
    } else if (HighAnalyticGeometryBanks.handles(levelId)) {
      raw = HighAnalyticGeometryBanks.generate(levelId, count, _random);
    } else if (levelId == 'H-GEO-02') {
      raw = _cyclePool(count, levelId, _sectorArcAreaPool());
    } else if (levelId == 'H-GEO-03') {
      raw = _cyclePool(count, levelId, _triangleAreaSinPool());
    } else if (levelId == 'H-GEO-06') {
      raw = _cyclePool(count, levelId, _graphPool(levelId, _sinGraphBasePool()));
    } else if (levelId == 'H-GEO-07') {
      raw = _cyclePool(count, levelId, _graphPool(levelId, _sinGraphAmpPool()));
    } else if (levelId == 'H-GEO-08') {
      raw = _cyclePool(count, levelId, _graphPool(levelId, _sinGraphPeriodPool()));
    } else if (levelId == 'H-GEO-09') {
      raw = _cyclePool(count, levelId, _graphPool(levelId, _sinGraphPhasePool()));
    } else if (levelId == 'H-GEO-10') {
      raw = _cyclePool(count, levelId, _graphPool(levelId, _sinGraphVertPool()));
    } else if (levelId == 'H-GEO-11') {
      raw = _cyclePool(count, levelId, _graphPool(levelId, _sinGraphFullPool()));
    } else if (levelId == 'H-GEO-12') {
      raw = _cyclePool(count, levelId, _graphPool(levelId, _cosGraphBasePool()));
    } else if (levelId == 'H-GEO-13') {
      raw = _cyclePool(count, levelId, _graphPool(levelId, _cosGraphAmpPool()));
    } else if (levelId == 'H-GEO-14') {
      raw = _cyclePool(count, levelId, _graphPool(levelId, _cosGraphPeriodPool()));
    } else if (levelId == 'H-GEO-15') {
      raw = _cyclePool(count, levelId, _graphPool(levelId, _cosGraphPhasePool()));
    } else if (levelId == 'H-GEO-16') {
      raw = _cyclePool(count, levelId, _graphPool(levelId, _cosGraphVertPool()));
    } else if (levelId == 'H-GEO-17') {
      raw = _cyclePool(count, levelId, _graphPool(levelId, _cosGraphFullPool()));
    } else if (levelId == 'H-GEO-18') {
      raw = _cyclePool(count, levelId, _graphPool(levelId, _tanGraphBasePool()));
    } else if (levelId == 'H-GEO-19') {
      raw = _cyclePool(count, levelId, _graphPool(levelId, _tanGraphScalePool()));
    } else if (levelId == 'H-GEO-20') {
      raw = _cyclePool(count, levelId, _graphPool(levelId, _tanGraphPeriodPool()));
    } else if (levelId == 'H-GEO-21') {
      raw = _cyclePool(count, levelId, _graphPool(levelId, _tanGraphFullPool()));
    } else if (levelId == 'H-GEO-53') {
      raw = _cyclePool(count, levelId, _conceptPool(levelId, _trigIdentitySpecialPool()));
    } else if (levelId == 'H-GEO-54') {
      raw = _cyclePool(count, levelId, _conceptPool(levelId, _trigEquationPool()));
    } else if (levelId == 'H-GEO-67') {
      raw = _cyclePool(count, levelId, _conceptPool(levelId, _trigAdditionFormulaPool()));
    } else if (levelId == 'H-GEO-68') {
      raw = _cyclePool(count, levelId, _conceptPool(levelId, _trigDoubleHalfAnglePool()));
    } else if (levelId == 'H-GEO-69') {
      raw = _cyclePool(count, levelId, _conceptPool(levelId, _trigLinearComboPool()));
    } else if (levelId == 'H-GEO-70') {
      raw = _cyclePool(count, levelId, _conceptPool(levelId, _trigInequalityPool()));
    } else if (levelId == 'H-GEO-71') {
      raw = _cyclePool(count, levelId, _coordTriangleAreaPool());
    } else if (levelId == 'H-GEO-72') {
      raw = _cyclePool(count, levelId, _tangentLengthPool());
    } else if (levelId == 'H-GEO-73') {
      raw = _cyclePool(count, levelId, _commonTangentPool());
    } else if (levelId == 'H-GEO-74') {
      raw = _cyclePool(count, levelId, _chordEquationPool());
    } else if (levelId == 'H-GEO-61') {
      raw = _cyclePool(count, levelId, _generalAngleFormPool());
    } else if (levelId == 'H-GEO-62') {
      raw = _cyclePool(count, levelId, _generalAngleQuadrantPool());
    } else if (levelId == 'H-GEO-63') {
      raw = _cyclePool(count, levelId, _generalAngleQuadrant2Pool());
    } else if (levelId == 'H-GEO-64') {
      raw = _cyclePool(count, levelId, _generalAngleFindOtherPool());
    } else if (levelId == 'H-GEO-65') {
      raw = _cyclePool(count, levelId, _generalAngleNthRelationPool());
    } else if (levelId == 'H-GEO-38') {
      raw = _cyclePool(count, levelId, _medianTheoremPool());
    } else if (levelId == 'H-GEO-36') {
      // 기울기만 (주관식)
      raw = _cyclePool(count, levelId, _perpendicularSlopePool());
    } else if (levelId == 'H-GEO-37') {
      // 점을 지나는 수직 직선의 방정식 (객관식)
      raw = _cyclePool(count, levelId, _perpendicularEquationMcPool());
    } else if (levelId == 'H-GEO-39') {
      raw = _cyclePool(count, levelId, _pointLineDistancePool());
    } else if (levelId == 'H-GEO-40') {
      // 표준형: 중심·반지름 읽기
      raw = _cyclePool(count, levelId, _circleStandardPool());
    } else if (levelId == 'H-GEO-41') {
      // 중심·반지름 → 방정식 쓰기
      raw = _cyclePool(count, levelId, _circleReversePool());
    } else if (levelId == 'H-GEO-42') {
      // 전개형 → 완전제곱·표준형
      raw = _cyclePool(count, levelId, _circleExpandedPool());
    } else if (levelId == 'H-GEO-43') {
      // k 조건·반지름·넓이
      raw = _cyclePool(count, levelId, _circleConditionPool());
    } else if (levelId == 'H-GEO-44') {
      // 원과 직선: d vs r → 교점 개수
      raw = _cyclePool(count, levelId, _circleLineRelationPool());
    } else if (levelId == 'H-GEO-45') {
      // 원과 직선의 교점 (연립)
      raw = _cyclePool(count, levelId, _circleLineIntersectionPool());
    } else if (levelId == 'H-GEO-46') {
      // 두 원의 위치 관계 — 1~9 표준형, 10번~ 전개형 (순서 유지)
      raw = _cyclePoolOrdered(count, _twoCirclesRelationPool());
    } else if (levelId == 'H-GEO-47') {
      // 두 원의 교점
      raw = _cyclePool(count, levelId, _twoCirclesIntersectionPool());
    } else if (levelId == 'H-GEO-48') {
      // 두 원의 공통현 (교점을 지나는 직선)
      raw = _cyclePool(count, levelId, _twoCirclesCommonChordPool());
    } else if (levelId == 'H-GEO-50') {
      raw = _cyclePool(count, levelId, _parallelTranslationPool());
    } else if (levelId == 'H-GEO-51') {
      raw = _cyclePool(count, levelId, _reflectionTransformPool());
    } else if (levelId == 'H-GEO-52') {
      raw = _cyclePool(count, levelId, _periodicFunctionPool());
    } else if (levelId == 'H-GEO-55') {
      raw = _cyclePool(count, levelId, _pointSlopeLinePool());
    } else if (levelId == 'H-GEO-56') {
      raw = _cyclePool(count, levelId, _twoPointLinePool());
    } else if (levelId == 'H-GEO-57') {
      raw = _cyclePool(count, levelId, _lineGeneralFormPool());
    } else if (levelId == 'H-GEO-58') {
      raw = _cyclePool(count, levelId, _twoLinesIntersectionPool());
    } else if (levelId == 'H-GEO-59') {
      raw = _cyclePool(count, levelId, _parallelPerpReviewPool());
    } else if (levelId == 'H-GEO-60') {
      raw = _cyclePool(count, levelId, _transformReviewPool());
    } else {
      final pool = switch (levelId) {
        'H-GEO-66' => _internalDivisionNumberLinePool(),
        'H-GEO-28' => _internalDivisionBasicPool(),
        'H-GEO-29' => _internalDivisionAppPool(),
        'H-GEO-30' => _externalDivisionBasicPool(),
        'H-GEO-31' => _externalDivisionAppPool(),
        'H-GEO-32' => _midpointBasicPool(),
        'H-GEO-33' => _midpointAppPool(),
        'H-GEO-34' => _centroidCoordBasicPool(),
        'H-GEO-35' => _centroidCoordAppPool(),
        _ => const <MathProblem>[],
      };
      raw = _cyclePool(count, levelId, pool);
    }
    final shown = _trigLevelIds.contains(levelId)
        ? [for (final p in raw) _hideTrigAnswerLabels(p)]
        : raw;
    // 요약=공식·풀이순서 / 상세=쉬운 따라하기 로 통일
    final scoped = HighTrigExplanation.applyToProblems(levelId, shown);
    return HighGeometryExplanation.applyToProblems(
      applyScaffoldDiagramPolicy(scoped),
    );
  }

  /// 삼각함수 줄기(호도법·일반각·부채꼴·삼각법칙·그래프·방정식) 레벨.
  static const _trigLevelIds = {
    'H-GEO-01', 'H-GEO-02', 'H-GEO-03', 'H-GEO-04', 'H-GEO-05',
    'H-GEO-06', 'H-GEO-07', 'H-GEO-08', 'H-GEO-09', 'H-GEO-10',
    'H-GEO-11', 'H-GEO-12', 'H-GEO-13', 'H-GEO-14', 'H-GEO-15',
    'H-GEO-16', 'H-GEO-17', 'H-GEO-18', 'H-GEO-19', 'H-GEO-20',
    'H-GEO-21', 'H-GEO-53', 'H-GEO-54', 'H-GEO-61', 'H-GEO-62',
    'H-GEO-63', 'H-GEO-64', 'H-GEO-65', 'H-GEO-67', 'H-GEO-68',
    'H-GEO-69', 'H-GEO-70',
  };

  static String _squash(String s) =>
      s.replaceAll(' ', '').replaceAll('−', '-').replaceAll('\n', '');

  /// 문제 그림의 식·설명 라벨이 정답을 미리 보여 주지 않게 한다.
  /// - 삼각함수 그래프: 문제에 이미 적힌 식만 남기고, 아니면 y = f(x). 보조 설명 줄은 뺀다.
  /// - 일반각 그림: 설명 줄을 비우고, 문제에 적힌 사분면만 강조한다.
  ///   사분면·위치를 묻는 문항은 그림을 초반 이해용으로만 보인다.
  static MathProblem _hideTrigAnswerLabels(MathProblem p) {
    final g = p.geometryExtras;
    if (g == null) return p;
    final q = _squash(p.question);
    late final GeometryDiagramExtras next;
    if (g.kind == GeometryDiagramKind.trigSinGraph) {
      final formula = g.labels.isNotEmpty ? g.labels.first : '';
      final given = formula.isNotEmpty && q.contains(_squash(formula));
      next = GeometryDiagramExtras(
        kind: g.kind,
        labels: [given ? formula : 'y = f(x)'],
        markedSides: g.markedSides,
        markedAngles: g.markedAngles,
        centerAngle: g.centerAngle,
        inscribedAngle: g.inscribedAngle,
        highlightOption: g.highlightOption,
        showHeightLine: g.showHeightLine,
        role: g.role,
      );
    } else if (g.kind == GeometryDiagramKind.generalAngle) {
      final labels = [...g.labels];
      if (labels.length > 1) labels[1] = '';
      // 동경 끝 숫자(°)가 정답이고 문제에 없으면 숫자를 숨긴다.
      if (labels.length > 2) {
        String bare(String v) => v.replaceAll('°', '').replaceAll(' ', '');
        final ang = bare(labels[2]);
        final givenAng = p.question.contains('$ang°');
        if (ang.isNotEmpty && bare(p.answer) == ang && !givenAng) {
          if (labels.length > 3) {
            labels[3] = 'hideAngle';
          } else {
            labels.add('hideAngle');
          }
        }
      }
      final sides = [...g.markedSides];
      if (sides.length > 1 && sides[1].isNotEmpty) {
        final hq = sides[1];
        final given = p.question.contains('Q$hq') ||
            p.question.contains('제$hq사분면');
        if (!given) sides[1] = '';
      }
      final asksQuadrant =
          p.question.contains('사분면') || p.question.contains('위치');
      next = GeometryDiagramExtras(
        kind: g.kind,
        labels: labels,
        markedSides: sides,
        markedAngles: g.markedAngles,
        centerAngle: g.centerAngle,
        inscribedAngle: g.inscribedAngle,
        highlightOption: g.highlightOption,
        showHeightLine: g.showHeightLine,
        role: asksQuadrant ? GeometryDiagramRole.scaffold : g.role,
      );
    } else {
      return p;
    }
    return MathProblem(
      question: p.question,
      answer: p.answer,
      explanation: p.explanation,
      hint: p.hint,
      intermediateSteps: p.intermediateSteps,
      symbols: p.symbols,
      horizontalLayout: p.horizontalLayout,
      answerPrefix: p.answerPrefix,
      functionExtras: p.functionExtras,
      geometryExtras: next,
      animalCounter: p.animalCounter,
      fractionShading: p.fractionShading,
      isOxQuiz: p.isOxQuiz,
      blackboardPages: p.blackboardPages,
      multipleChoiceGridLayout: p.multipleChoiceGridLayout,
      practiceTypeId: p.practiceTypeId,
    );
  }

  /// 공개: 테스트·다른 생성기에서도 동일 정책 적용 가능
  static List<MathProblem> applyScaffoldDiagramPolicy(
    List<MathProblem> problems, {
    int scaffoldCount = scaffoldDiagramProblemCount,
  }) {
    if (problems.isEmpty) return problems;
    return [
      for (var i = 0; i < problems.length; i++)
        _shouldKeepDiagram(problems[i], i, scaffoldCount)
            ? problems[i]
            : problems[i].withoutGeometryDiagram(),
    ];
  }

  static bool _shouldKeepDiagram(MathProblem p, int index, int scaffoldCount) {
    final g = p.geometryExtras;
    if (g == null && p.functionExtras == null) return true;
    // 필수 도형: 전 문항 유지
    if (g != null && g.role == GeometryDiagramRole.essential) return true;
    // 이해용(scaffold) 또는 role 미지정 좌표 계열: 초반만
    if (g != null && g.role == GeometryDiagramRole.scaffold) {
      return index < scaffoldCount;
    }
    // functionExtras만 있는 경우 등은 유지 (그래프 문항)
    if (g == null && p.functionExtras != null) return true;
    return index < scaffoldCount;
  }

  List<MathProblem> _cyclePool(
    int count,
    String seedId,
    List<MathProblem> pool,
  ) {
    if (pool.isEmpty) return [];
    final rng = Random(_seed(seedId) + _random.nextInt(9999));
    final shuffled = List<MathProblem>.from(pool)..shuffle(rng);
    return [for (var i = 0; i < count; i++) shuffled[i % shuffled.length]];
  }

  List<MathProblem> _graphPool(String levelId, List<MathProblem> legacy) => [
        ..._expandedTrigGraphPool(levelId),
        ...legacy,
      ];

  List<MathProblem> _conceptPool(String levelId, List<MathProblem> legacy) => [
        ..._expandedTrigConceptPool(levelId),
        ...legacy,
      ];

  /// 셔플 없이 순서 유지 (H-GEO-46: 앞 표준형 → 뒤 전개형)
  List<MathProblem> _cyclePoolOrdered(int count, List<MathProblem> pool) {
    if (pool.isEmpty) return [];
    return [for (var i = 0; i < count; i++) pool[i % pool.length]];
  }

  int _seed(String id) => id.codeUnits.fold(0, (a, b) => a + b);

  /// H-GEO-38 파푸스(아폴로니오스) 중선정리
  /// △ABC, M: BC의 중점, 중선 AM = m_a
  ///  b² + c² = 2m_a² + a²/2
  ///  m_a² = (2b² + 2c² − a²) / 4
  List<MathProblem> _medianTheoremPool() {
    final pool = <MathProblem>[];

    // 고정 예제 (이론 정렬)
    pool.add(
      MathProblem(
        question:
            '△ABC에서 BC=a=6, AB=c=5, AC=b=5 이고 M은 BC의 중점이다.\n'
            '중선 AM의 길이의 제곱 m² 의 값은?',
        answer: '16',
        explanation:
            '중선정리: m² = (2b²+2c²−a²)/4\n'
            '= (2·25+2·25−36)/4 = (50+50−36)/4 = 64/4 = 16\n'
            '(이등변: 높이=중선 → √(25−9)=4, 4²=16)',
        horizontalLayout: true,
        hint: 'm² = (2b²+2c²−a²)/4',
      ),
    );
    pool.add(
      MathProblem(
        question:
            '중선정리에 따르면, M이 BC의 중점일 때\n'
            'AB² + AC² = 2(AM² + □) 에서 □에 알맞은 것은?\n'
            '(BM 또는 CM의 길이의 제곱)',
        answer: 'BM²',
        explanation:
            'AB² + AC² = 2(AM² + BM²)\n'
            '(BM = CM = a/2 이므로 BM² = a²/4)',
        // answer as BM² might fail numeric grading - use numeric form instead
        horizontalLayout: true,
      ),
    );

    // Fix the second problem - use numeric multiple choice style or ask for a²/4 when a known
    pool.removeLast();
    pool.add(
      MathProblem(
        question:
            '△ABC에서 M은 BC의 중점, BC=10 이다.\n'
            '중선정리 AB²+AC² = 2(AM² + k) 에서 k 의 값은?\n'
            '(k = BM²)',
        answer: '25',
        explanation: 'BM = BC/2 = 5 → BM² = 25 = a²/4',
        horizontalLayout: true,
        hint: 'BM = a/2',
      ),
    );

    // Parametric: sides that give integer m²
    // (a,b,c) with m_a² = (2b²+2c²-a²)/4 integer
    final triples = <(int a, int b, int c)>[
      (6, 5, 5),
      (8, 5, 5),
      (10, 8, 6), // 6-8-10 right
      (10, 10, 12),
      (14, 15, 13),
      (12, 10, 10),
      (16, 10, 10),
      (18, 15, 15),
      (20, 16, 12), // scaled 3-4-5
      (8, 10, 6),
      (4, 5, 5),
      (2, 3, 3),
    ];

    for (final (a, b, c) in triples) {
      // median to side a (BC=a)
      final num = 2 * b * b + 2 * c * c - a * a;
      if (num <= 0 || num % 4 != 0) continue;
      final m2 = num ~/ 4;
      pool.add(
        MathProblem(
          question:
              '△ABC에서 BC=$a, AC=$b, AB=$c 이다.\n'
              'M이 BC의 중점일 때, 중선 AM 길이의 제곱은?',
          answer: '$m2',
          explanation:
              'm² = (2·${b}² + 2·${c}² − ${a}²)/4\n'
              '= (${2 * b * b} + ${2 * c * c} − ${a * a})/4\n'
              '= $num/4 = $m2',
          horizontalLayout: true,
          hint: 'm² = (2b²+2c²−a²)/4',
        ),
      );
      // ask 2m² + a²/2 = b²+c² check value of b²+c²
      final sum = b * b + c * c;
      final halfA2 = (a * a) % 2 == 0 ? a * a ~/ 2 : null;
      if (halfA2 != null) {
        pool.add(
          MathProblem(
            question:
                '△ABC에서 BC=$a, AC=$b, AB=$c, M은 BC의 중점이다.\n'
                '중선정리에 의해 AB² + AC² 의 값은?',
            answer: '$sum',
            explanation:
                'AB²+AC² = ${c}²+${b}² = $sum\n'
                '검산: 2m² + a²/2 = 2·$m2 + $halfA2 = ${2 * m2 + halfA2}',
            horizontalLayout: true,
          ),
        );
      }
    }

    pool.add(
      MathProblem(
        question:
            '이등변삼각형 ABC에서 AB=AC=5, BC=6 이다.\n'
            '밑변 BC의 중점에서 꼭짓점 A로 그은 중선의 길이는?',
        answer: '4',
        explanation:
            'm² = (2·25+2·25−36)/4 = 16 → m=4\n'
            '(높이 h: 3-4-5 → h=4)',
        horizontalLayout: true,
      ),
    );

    // 응용: 한 변 찾기
    // b²+c² = 2m² + a²/2 → a² = 2(b²+c²-2m²)
    pool.add(
      MathProblem(
        question:
            '△ABC에서 AB=c=13, AC=b=15, BC의 중선 AM=14 이다.\n'
            'BC의 길이 a 의 값은? (a>0)',
        answer: '14',
        explanation:
            'm² = (2b²+2c²−a²)/4\n'
            '14² = (2·15²+2·13²−a²)/4\n'
            '196·4 = 2·225+2·169 − a²\n'
            '784 = 450+338 − a² = 788 − a²\n'
            'a² = 4 → a=2? wait recalc\n',
        horizontalLayout: true,
      ),
    );
    // Fix: 196*4=784, 2*225=450, 2*169=338, sum=788, a²=788-784=4, a=2
    // That's a degenerate-ish very flat triangle - still valid mathematically
    // Better triple: b=10, c=10, m=8 → 64=(2*100+2*100-a²)/4 = (400-a²)/4 → 256=400-a² → a²=144 a=12
    pool.removeLast();
    pool.add(
      MathProblem(
        question:
            '이등변삼각형 ABC에서 AB=AC=10, 중선 AM=8 이다.\n'
            '(M은 BC의 중점) 밑변 BC의 길이는?',
        answer: '12',
        explanation:
            'm²=(2b²+2c²−a²)/4\n'
            '64 = (200+200−a²)/4\n'
            '256 = 400 − a² → a²=144 → a=12',
        horizontalLayout: true,
        hint: 'a² = 2b²+2c²−4m²',
      ),
    );

    // 점 P에 대한 형태: PA²+PB² = 2PM² + (1/2)AB² (M midpoint of AB)
    // When P coincides with... find min when M fixed: min of PA²+PB² is AB²/2 when P=M
    pool.add(
      MathProblem(
        question:
            '선분 AB의 길이가 10, M은 AB의 중점이다.\n'
            '점 P가 M과 일치할 때 PA² + PB² 의 최솟값은?',
        answer: '50',
        explanation:
            'PA²+PB² = 2PM² + (1/2)AB²\n'
            'P=M이면 PM=0 → (1/2)·100 = 50',
        horizontalLayout: true,
        hint: 'PA²+PB² = 2PM² + AB²/2',
      ),
    );
    pool.add(
      MathProblem(
        question:
            '선분 AB=6, M은 중점, PM=4 일 때\n'
            'PA² + PB² 의 값은?',
        answer: '50',
        explanation:
            'PA²+PB² = 2·PM² + AB²/2\n'
            '= 2·16 + 36/2 = 32+18 = 50',
        horizontalLayout: true,
      ),
    );

    // MC-style concept as number: which formula? skip

    // More m² problems with random-like fixed list
    for (final (a, b, c) in [
      (12, 13, 13),
      (16, 17, 15),
      (18, 20, 16),
      (24, 25, 25),
      (9, 10, 17), // check: 2*100+2*289-81=200+578-81=697, 697/4 not int skip
    ]) {
      final num = 2 * b * b + 2 * c * c - a * a;
      if (num <= 0 || num % 4 != 0) continue;
      final m2 = num ~/ 4;
      pool.add(
        MathProblem(
          question:
              '△ABC의 세 변이 a=BC=$a, b=AC=$b, c=AB=$c 일 때\n'
              '변 a에 대한 중선의 길이의 제곱은?',
          answer: '$m2',
          explanation: 'm_a² = (2b²+2c²−a²)/4 = $num/4 = $m2',
          horizontalLayout: true,
        ),
      );
    }

    // 개념: a/2 값
    pool.add(
      MathProblem(
        question:
            '△ABC에서 BC=14, M은 BC의 중점이다.\n'
            '중선정리식 2(AM²+BM²) 에서 BM 의 값은?',
        answer: '7',
        explanation: 'BM = BC/2 = 7',
        horizontalLayout: true,
      ),
    );

    // 3 medians sum of squares: m_a²+m_b²+m_c² = (3/4)(a²+b²+c²)
    pool.add(
      MathProblem(
        question:
            '△ABC에서 a=6, b=8, c=10 일 때\n'
            '세 중선의 길이의 제곱의 합 m_a²+m_b²+m_c² 은?',
        answer: '75',
        explanation:
            'm_a²+m_b²+m_c² = (3/4)(a²+b²+c²)\n'
            '= (3/4)(36+64+100) = (3/4)·200 = 150? wait\n'
            'Actually (3/4)*200 = 150. Recalc formula.',
        horizontalLayout: true,
      ),
    );
    // Standard: m_a²+m_b²+m_c² = 3/4 (a²+b²+c²)
    // (3/4)*200 = 150
    pool.removeLast();
    pool.add(
      MathProblem(
        question:
            '△ABC에서 a=6, b=8, c=10 일 때\n'
            '세 중선의 길이의 제곱의 합은?',
        answer: '150',
        explanation:
            'm_a²+m_b²+m_c² = (3/4)(a²+b²+c²)\n'
            '= (3/4)(36+64+100) = (3/4)·200 = 150',
        horizontalLayout: true,
        hint: '합 = (3/4)(a²+b²+c²)',
      ),
    );

    // verify each median for 6-8-10:
    // m_a to a=6: (2*64+2*100-36)/4 = (128+200-36)/4=292/4=73
    // m_b to b=8: (2*36+2*100-64)/4=(72+200-64)/4=208/4=52
    // m_c to c=10: (2*36+2*64-100)/4=(72+128-100)/4=100/4=25
    // sum=73+52+25=150 OK

    pool.add(
      MathProblem(
        question: '직각삼각형의 빗변이 10일 때, 빗변에 그은 중선의 길이는?',
        answer: '5',
        explanation:
            '빗변 중점은 외심 → 중선 = 빗변/2 = 5\n'
            '중선정리 검산: 3-4-5 등에서 m_c²=(2·9+2·16−25)/4=25/4, m=5/2 for hyp=5; for hyp=10, m=5',
        horizontalLayout: true,
        geometryExtras: const GeometryDiagramExtras(
          kind: GeometryDiagramKind.centroidMedian,
          labels: ['pappus', 'right'],
          role: GeometryDiagramRole.scaffold,
        ),
      ),
    );

    return pool;
  }

  /// 내분·외분·중점·무게중심 — **이해용** 도형 (세션 앞 5문항만 표시)
  GeometryDiagramExtras _coordExtras({
    required String type,
    required String hi,
    required String caption,
    required List<String> coords,
    GeometryDiagramRole role = GeometryDiagramRole.scaffold,
  }) {
    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.coordinateDivision,
      labels: [type, hi, caption],
      markedSides: coords,
      role: role,
    );
  }

  /// 수직선 내분 터치 — 전 문항 도형 유지 (essential)
  GeometryDiagramExtras _numberLineInternalExtras({
    required int a,
    required int b,
    required int m,
    required int n,
    required int p,
    required int lineMin,
    required int lineMax,
    String t = '',
  }) {
    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.numberLineInternalDivision,
      labels: t.isEmpty
          ? ['internal', 'P', 'AP:PB = $m:$n']
          : ['internal', 'P', 'AP:PB = $m:$n', t],
      markedSides: ['$a', '$b', '$m', '$n', '$p', '$lineMin', '$lineMax'],
      role: GeometryDiagramRole.essential,
    );
  }

  /// 수직선 위 서로 다른 두 점 A,B 와 비 m:n → 내분점 P를 터치로 고름.
  List<MathProblem> _internalDivisionNumberLinePool() {
    final out = <MathProblem>[];
    final seen = <String>{};
    final ratios = [
      (1, 1),
      (1, 2),
      (2, 1),
      (1, 3),
      (3, 1),
      (2, 3),
      (3, 2),
      (1, 4),
      (4, 1),
      (3, 5),
      (5, 3),
    ];
    var t0 = 0;
    var t1 = 0;
    for (var a = -6; a <= 10; a++) {
      for (var b = a + 2; b <= a + 14; b++) {
        for (final (m, n) in ratios) {
          final den = m + n;
          final num = n * a + m * b;
          if (num % den != 0) continue;
          final p = num ~/ den;
          if (p == a || p == b) continue;
          if (p <= min(a, b) || p >= max(a, b)) continue;
          final isMid = m == 1 && n == 1;
          if (isMid && t1 >= 24) continue;
          if (!isMid && t0 >= 24) continue;
          final key = '$a|$b|$m:$n';
          if (!seen.add(key)) continue;
          final lo = min(a, b);
          final hi = max(a, b);
          final type = isMid ? 't1' : 't0';
          out.add(
            MathProblem(
              question:
                  '수직선 위 서로 다른 두 점 A($a), B($b)를 '
                  '$m:$n 으로 내분하는 점 P의 위치를 골라.\n'
                  '(수직선에서 P를 터치해. AP:PB = $m:$n)',
              answer: '$p',
              explanation:
                  '수직선에서 내분 (AP:PB = m:n)\n'
                  'P = (n·A + m·B)/(m+n)\n'
                  '  = ($n·$a + $m·$b)/($m+$n)\n'
                  '  = $num/$den = $p\n\n'
                  '맞은편 비를 곱한다: A에 n, B에 m',
              geometryExtras: _numberLineInternalExtras(
                a: a,
                b: b,
                m: m,
                n: n,
                p: p,
                lineMin: lo - 1,
                lineMax: hi + 1,
                t: type,
              ),
            ),
          );
          if (isMid) {
            t1++;
          } else {
            t0++;
          }
          if (t0 >= 24 && t1 >= 24) break;
        }
        if (t0 >= 24 && t1 >= 24) break;
      }
      if (t0 >= 24 && t1 >= 24) break;
    }

    var t2 = 0;
    for (var a = -4; a <= 8 && t2 < 24; a++) {
      for (var b = a + 3; b <= a + 12 && t2 < 24; b++) {
        for (final (m, n) in [(1, 2), (2, 1), (1, 3), (3, 1), (2, 3)]) {
          final den = m + n;
          final num = n * a + m * b;
          if (num % den != 0) continue;
          final p = num ~/ den;
          if (p <= min(a, b) || p >= max(a, b)) continue;
          final key = 'c|$a|$b|$m:$n';
          if (!seen.add(key)) continue;
          out.add(
            MathProblem(
              question: '수직선 위 A($a), B($b)를 $m:$n으로 내분하는 점 P의 좌표는?',
              answer: '$p',
              explanation:
                  'P = (nA + mB)/(m+n)\n'
                  '  = ($n·$a + $m·$b)/$den = $p',
              geometryExtras: _numberLineInternalExtras(
                a: a,
                b: b,
                m: m,
                n: n,
                p: p,
                lineMin: min(a, b) - 1,
                lineMax: max(a, b) + 1,
                t: 't2',
              ),
            ),
          );
          t2++;
          if (t2 >= 24) break;
        }
      }
    }

    var t3 = 0;
    for (var a = -5; a <= 7 && t3 < 24; a++) {
      for (var b = a + 4; b <= a + 12 && t3 < 24; b++) {
        for (final (m, n) in [(2, 1), (1, 2), (3, 1), (1, 3)]) {
          final den = m + n;
          final num = n * a + m * b;
          if (num % den != 0) continue;
          final p = num ~/ den;
          if (p <= min(a, b) || p >= max(a, b)) continue;
          final key = 'v|$a|$b|$m:$n';
          if (!seen.add(key)) continue;
          out.add(
            MathProblem(
              question: 'A($a), B($b)를 $m:$n으로 나눈 내분점의 값은?',
              answer: '$p',
              explanation:
                  '맞은편 비를 곱해. A에 n=$n, B에 m=$m.\n'
                  'P=($n·$a+$m·$b)/$den=$p',
              geometryExtras: _numberLineInternalExtras(
                a: a,
                b: b,
                m: m,
                n: n,
                p: p,
                lineMin: min(a, b) - 1,
                lineMax: max(a, b) + 1,
                t: 't3',
              ),
            ),
          );
          t3++;
          if (t3 >= 24) break;
        }
      }
    }
    return out;
  }

  /// 내분: P = ((n·x₁+m·x₂)/(m+n), (n·y₁+m·y₂)/(m+n)), AP:PB = m:n
  /// 두 좌표가 모두 **정수로 정확히** 나누어떨어질 때만 반환 (반올림·버림 금지).
  (int px, int py)? _internalExact(
    int ax,
    int ay,
    int bx,
    int by,
    int m,
    int n,
  ) {
    final den = m + n;
    if (den == 0) return null;
    final nx = n * ax + m * bx;
    final ny = n * ay + m * by;
    if (nx % den != 0 || ny % den != 0) return null;
    return (nx ~/ den, ny ~/ den);
  }

  /// 외분: P = ((-n·x₁+m·x₂)/(m-n), …), AP:PB = m:n (m≠n)
  /// 정수로 정확히 나누어떨어질 때만 반환.
  (int px, int py)? _externalExact(
    int ax,
    int ay,
    int bx,
    int by,
    int m,
    int n,
  ) {
    final den = m - n;
    if (den == 0) return null;
    final nx = -n * ax + m * bx;
    final ny = -n * ay + m * by;
    if (nx % den != 0 || ny % den != 0) return null;
    return (nx ~/ den, ny ~/ den);
  }

  List<MathProblem> _internalDivisionBasicPool() {
    final out = <MathProblem>[];
    final seen = <String>{};
    final ratios = [
      (1, 1),
      (1, 2),
      (2, 1),
      (1, 3),
      (3, 1),
      (2, 3),
      (3, 2),
      (1, 4),
      (4, 1),
      (3, 5),
      (5, 3),
    ];
    // 좌표·비 바꾸며, 내분 결과가 정수인 경우만 채움
    for (var ax = -6; ax <= 8; ax++) {
      for (var ay = -4; ay <= 10; ay++) {
        for (var bx = ax + 1; bx <= ax + 12; bx++) {
          for (var by = ay - 6; by <= ay + 10; by++) {
            if (ax == bx && ay == by) continue;
            for (final (m, n) in ratios) {
              final p = _internalExact(ax, ay, bx, by, m, n);
              if (p == null) continue;
              final (px, py) = p;
              // P가 A 또는 B와 겹치면 제외 (내분 degenerate)
              if ((px == ax && py == ay) || (px == bx && py == by)) continue;
              final key = '$ax,$ay|$bx,$by|$m:$n';
              if (!seen.add(key)) continue;
              final askX = seen.length.isEven;
              out.add(
                MathProblem(
                  question:
                      '그림과 같이 두 점 A($ax, $ay), B($bx, $by)를 '
                      '$m:$n로 내분하는 점 P의 ${askX ? 'x' : 'y'}좌표는?',
                  answer: askX ? '$px' : '$py',
                  explanation: HighGeometryExplanation.build(
                    formula: 'P = ((n x₁ + m x₂)/(m+n), (n y₁ + m y₂)/(m+n))',
                    steps: [
                      '비 m:n을 확인해',
                      'A에 n, B에 m을 곱해',
                      '분모 m+n으로 나눠',
                      'P가 선분 안인지 봐',
                    ],
                    solutionSteps:
                        '① 비 $m:$n → A에 $n, B에 $m.\n'
                        '② P=(($n·$ax+$m·$bx)/${m + n}, ($n·$ay+$m·$by)/${m + n})=($px, $py).\n'
                        '※ 주의: A에 $m을 곱하면 비가 뒤집힌다. P($px, $py)가 A와 B 사이인지 확인한다.',
                    tips: const [
                      '예: A=2, B=8, 1:2에서 A에 1을 곱하면 P=6(2:1). A에는 맞은편 n을 곱한다.',
                      '칸 비 AP:PB가 문제의 m:n과 같아야 한다.',
                    ],
                  ),
                  geometryExtras: _coordExtras(
                    type: 'internal',
                    hi: 'P',
                    caption: '', // 하단 AP:PB = m:n 곡선 표기
                    coords: [
                      '$ax',
                      '$ay',
                      '$bx',
                      '$by',
                      '$m',
                      '$n',
                      askX ? '?' : '$px',
                      askX ? '$py' : '?',
                    ],
                  ),
                ),
              );
              if (out.length >= 60) return out;
            }
          }
        }
      }
    }
    return out;
  }

  List<MathProblem> _internalDivisionAppPool() {
    // 그래프: 숫자 좌표는 확정값, 미지수 문자는 유지 → 드로잉이 비율로 위치 복원
    return [
      MathProblem(
        question:
            '두 점 A(2, k)와 B(8, 10)을 1:2로 내분하는 점 P의 y좌표가 8일 때 '
            '정수 k는?',
        answer: '7',
        explanation: HighGeometryExplanation.build(
          formula: 'P_y = (n·k + m·y₂)/(m+n)',
          steps: ['y 공식만 써', '분모 m+n을 곱해', 'k를 구해'],
          solutionSteps:
              '① 1:2 내분 → (2k+10)/3=8.\n'
              '② 양변에 3을 곱해 2k+10=24 → k=7.\n'
              '③ 검산 A(2,7), B(8,10) → P(4,8).\n'
              '※ 주의: 분모를 빼먹고 2k+10=8로 두면 k=−1. 먼저 ×(m+n) 한다.',
          tips: const [
            '예: A=2, B=8, 1:2에서 비를 뒤집으면 P=6. A에는 맞은편 n을 곱한다.',
            '구한 P가 선분 안인지 확인한다.',
          ],
        ),
        geometryExtras: _coordExtras(
          type: 'internal',
          hi: 'P',
          caption: '',
          coords: ['2', 'k', '8', '10', '1', '2', '4', '8'],
        ),
      ),
      MathProblem(
        question:
            '두 점 A(a, 0)와 B(6, 6)을 2:1로 내분하는 점 P의 x좌표가 4일 때 '
            '정수 a는?',
        answer: '0',
        explanation:
            '내분 2:1 → P_x = (1·a + 2·6)/(2+1) = 4\n'
            'a + 12 = 12 → a = 0\n'
            '검증: P(4, 4)',
        geometryExtras: _coordExtras(
          type: 'internal',
          hi: 'P',
          caption: '',
          coords: ['a', '0', '6', '6', '2', '1', '4', '4'],
        ),
      ),
      MathProblem(
        question:
            '두 점 A(-2, 1)와 B(4, b)를 1:1로 내분하는 점 P의 y좌표가 5일 때 '
            '정수 b는?',
        answer: '9',
        explanation:
            '1:1 내분 = 중점\n'
            'P_y = (1 + b)/2 = 5 → b = 9',
        geometryExtras: _coordExtras(
          type: 'internal',
          hi: 'P',
          caption: '',
          coords: ['-2', '1', '4', 'b', '1', '1', '1', '5'],
        ),
      ),
      MathProblem(
        question:
            '두 점 A(3, k)와 B(9, 15)을 1:2로 내분하는 점 P의 y좌표가 11일 때 '
            '정수 k는?',
        answer: '9',
        explanation: 'P_y = (2·k + 1·15)/3 = 11 → 2k + 15 = 33 → k = 9',
        geometryExtras: _coordExtras(
          type: 'internal',
          hi: 'P',
          caption: '',
          coords: ['3', 'k', '9', '15', '1', '2', '7', '11'],
        ),
      ),
      MathProblem(
        question:
            '두 점 A(0, 2)와 B(a, 14)를 2:1로 내분하는 점 P의 x좌표가 6일 때 '
            '정수 a는?',
        answer: '9',
        explanation: 'P_x = (1·0 + 2·a)/3 = 6 → 2a = 18 → a = 9',
        geometryExtras: _coordExtras(
          type: 'internal',
          hi: 'P',
          caption: '',
          coords: ['0', '2', 'a', '14', '2', '1', '6', '10'],
        ),
      ),
      MathProblem(
        question:
            '두 점 A(1, 4)와 B(7, b)를 1:2로 내분하는 점 P의 y좌표가 6일 때 '
            '정수 b는?',
        answer: '10',
        explanation:
            'P_y = (2·4 + 1·b)/3 = 6 → 8 + b = 18 → b = 10\n'
            '검증: A(1,4), B(7,10) → P_y = (8+10)/3 = 6',
        geometryExtras: _coordExtras(
          type: 'internal',
          hi: 'P',
          caption: '',
          coords: ['1', '4', '7', 'b', '1', '2', '3', '6'],
        ),
      ),
    ];
  }

  List<MathProblem> _externalDivisionBasicPool() {
    final out = <MathProblem>[];
    final seen = <String>{};
    final ratios = [(2, 1), (3, 1), (3, 2), (4, 1), (5, 2), (5, 3)];
    for (var ax = -4; ax <= 6; ax++) {
      for (var ay = -4; ay <= 8; ay++) {
        for (var bx = ax + 1; bx <= ax + 10; bx++) {
          for (var by = ay - 4; by <= ay + 8; by++) {
            if (ax == bx && ay == by) continue;
            for (final (m, n) in ratios) {
              final p = _externalExact(ax, ay, bx, by, m, n);
              if (p == null) continue;
              final (px, py) = p;
              if ((px == ax && py == ay) || (px == bx && py == by)) continue;
              final key = '$ax,$ay|$bx,$by|$m:$n';
              if (!seen.add(key)) continue;
              final askX = seen.length.isEven;
              out.add(
                MathProblem(
                  question:
                      '그림과 같이 두 점 A($ax, $ay), B($bx, $by)를 '
                      '$m:$n로 외분하는 점 P의 ${askX ? 'x' : 'y'}좌표는?',
                  answer: askX ? '$px' : '$py',
                  explanation: HighGeometryExplanation.build(
                    formula:
                        '외분 P = ((−n x₁ + m x₂)/(m−n), (−n y₁ + m y₂)/(m−n))',
                    steps: [
                      'm≠n인지 확인해',
                      'A 앞에 −n, 분모 m−n',
                      '해당 좌표를 계산해',
                      'P가 선분 밖인지 봐',
                    ],
                    solutionSteps:
                        '① 비 $m:$n 외분, 분모 ${m - n}.\n'
                        '② P=($px, $py).\n'
                        '※ 주의: 분모 m+n=${m + n}으로 나누면 내분이 되어 선분 안 점이 나온다.',
                    tips: const [
                      '예: A(1,2), B(7,8), 3:1을 내분하면 안쪽. 외분은 P(10,11)처럼 B 밖.',
                      '답이 선분 안에 있으면 공식을 다시 본다.',
                    ],
                  ),
                  geometryExtras: _coordExtras(
                    type: 'external',
                    hi: 'P',
                    caption: '',
                    coords: [
                      '$ax',
                      '$ay',
                      '$bx',
                      '$by',
                      '$m',
                      '$n',
                      askX ? '?' : '$px',
                      askX ? '$py' : '?',
                    ],
                  ),
                ),
              );
              if (out.length >= 50) return out;
            }
          }
        }
      }
    }
    return out;
  }

  List<MathProblem> _externalDivisionAppPool() {
    return [
      MathProblem(
        question:
            '두 점 A(2, k)와 B(8, 4)를 3:1로 외분하는 점 P의 y좌표가 2일 때 '
            '정수 k는?',
        answer: '8',
        explanation:
            '외분 3:1 → P_y = (-1·k + 3·4)/(3-1) = (12-k)/2 = 2\n'
            '12 - k = 4 → k = 8\n'
            '검증: P_x = (-1·2 + 3·8)/2 = 22/2 = 11 → P(11, 2)',
        geometryExtras: _coordExtras(
          type: 'external',
          hi: 'P',
          caption: '',
          coords: ['2', 'k', '8', '4', '3', '1', '11', '2'],
        ),
      ),
      MathProblem(
        question:
            '두 점 A(a, 4)와 B(10, 4)를 3:2로 외분하는 점 P의 x좌표가 16일 때 '
            '정수 a는?',
        answer: '7',
        explanation: 'P_x = (-2·a + 3·10)/(3-2) = 30 - 2a = 16 → a = 7',
        geometryExtras: _coordExtras(
          type: 'external',
          hi: 'P',
          caption: '',
          coords: ['a', '4', '10', '4', '3', '2', '16', '4'],
        ),
      ),
      MathProblem(
        question:
            '두 점 A(2, k)와 B(8, 4)를 2:1로 외분하는 점 P의 y좌표가 10일 때 '
            '정수 k는?',
        answer: '-2',
        explanation: 'P_y = (-1·k + 2·4)/(2-1) = 8 - k = 10 → k = -2',
        geometryExtras: _coordExtras(
          type: 'external',
          hi: 'P',
          caption: '',
          coords: ['2', 'k', '8', '4', '2', '1', '14', '10'],
        ),
      ),
      MathProblem(
        question:
            '두 점 A(0, 0)와 B(b, 6)를 2:1로 외분하는 점 P의 x좌표가 8일 때 '
            '정수 b는?',
        answer: '4',
        explanation:
            'P_x = (-1·0 + 2·b)/(2-1) = 2b = 8 → b = 4\n'
            '검증: P_y = 2·6 = 12 → P(8, 12) (B 연장 방향)',
        geometryExtras: _coordExtras(
          type: 'external',
          hi: 'P',
          caption: '',
          coords: ['0', '0', 'b', '6', '2', '1', '8', '12'],
        ),
      ),
      MathProblem(
        question: '두 점 A(1, 2)와 B(7, 8)를 3:1로 외분하는 점 P의 x좌표는?',
        answer: '10',
        explanation:
            'P_x = (-1·1 + 3·7)/(3-1) = (-1+21)/2 = 10\n'
            'P_y = (-1·2 + 3·8)/2 = 22/2 = 11 → P(10, 11)',
        geometryExtras: _coordExtras(
          type: 'external',
          hi: 'P',
          caption: '',
          coords: ['1', '2', '7', '8', '3', '1', '?', '11'],
        ),
      ),
    ];
  }

  List<MathProblem> _midpointBasicPool() {
    final pts = [
      (2, 4, 8, 10),
      (0, 0, 6, 0),
      (-4, 2, 4, 8),
      (1, 5, 9, 1),
      (-6, 3, 2, 11),
      (-3, -1, 5, 7),
      (0, 4, 8, 4),
      (-2, 0, 4, 6),
    ];
    final out = <MathProblem>[];
    for (var i = 0; i < pts.length; i++) {
      final (ax, ay, bx, by) = pts[i];
      // 중점은 합이 짝수일 때 반정수 제외
      if ((ax + bx).isOdd || (ay + by).isOdd) continue;
      final mx = (ax + bx) ~/ 2;
      final my = (ay + by) ~/ 2;
      final askX = i.isEven;
      out.add(
        MathProblem(
          question:
              '그림과 같이 두 점 A($ax, $ay), B($bx, $by)의 '
              '중점 M의 ${askX ? 'x' : 'y'}좌표는?',
          answer: askX ? '$mx' : '$my',
          explanation: '중점 M = ((x₁+x₂)/2, (y₁+y₂)/2) = ($mx, $my).',
          geometryExtras: _coordExtras(
            type: 'midpoint',
            hi: 'M',
            caption: '중점 M($mx, $my)',
            coords: [
              '$ax',
              '$ay',
              '$bx',
              '$by',
              '',
              '',
              askX ? '?' : '$mx',
              askX ? '$my' : '?',
            ],
          ),
        ),
      );
    }
    return out;
  }

  List<MathProblem> _midpointAppPool() {
    return [
      MathProblem(
        question: '두 점 A(a, 2)와 B(6, b)의 중점이 M(4, 5)일 때 a+b의 값은?',
        answer: '10',
        explanation: '(a+6)/2 = 4 → a = 2. (2+b)/2 = 5 → b = 8. a+b = 10.',
        geometryExtras: _coordExtras(
          type: 'midpoint',
          hi: 'M',
          caption: '중점 M(4, 5)',
          coords: ['a', '2', '6', 'b', '', '', '4', '5'],
        ),
      ),
      MathProblem(
        question: '두 점 A(-2, k)와 B(4, 7)의 중점의 y좌표가 5일 때 정수 k는?',
        answer: '3',
        explanation: '(k + 7)/2 = 5 → k = 3.',
        geometryExtras: _coordExtras(
          type: 'midpoint',
          hi: 'M',
          caption: '중점 M의 y=5',
          coords: ['-2', 'k', '4', '7', '', '', '1', '5'],
        ),
      ),
      MathProblem(
        question: '두 점 A(a, -1)와 B(5, 7)의 중점의 x좌표가 2일 때 정수 a는?',
        answer: '-1',
        explanation: '(a + 5)/2 = 2 → a + 5 = 4 → a = -1.',
        geometryExtras: _coordExtras(
          type: 'midpoint',
          hi: 'M',
          caption: '중점 M의 x=2',
          coords: ['a', '-1', '5', '7', '', '', '2', '3'],
        ),
      ),
      MathProblem(
        question:
            '직선 y = 2x + 1 위의 두 점 A(a, 2a+1), B(b, 2b+1)의 중점이 (3, 7)일 때 '
            'a+b의 값은? (a < b)',
        answer: '6',
        explanation: '(a+b)/2 = 3 → a+b = 6.',
        geometryExtras: _coordExtras(
          type: 'midpoint',
          hi: 'M',
          caption: '직선 위 두 점의 중점 M(3, 7)',
          coords: ['a', '2a+1', 'b', '2b+1', '', '', '3', '7'],
        ),
      ),
    ];
  }

  /// 무게중심 객관식 보기: 정답 좌표 + 흔한 오답 (중점·한 좌표 교환 등)
  List<String> _centroidMcOptions(int gx, int gy) {
    final correct = '($gx, $gy)';
    final pool = <String>{
      correct,
      '($gy, $gx)',
      '(${gx + 1}, $gy)',
      '($gx, ${gy + 1})',
      '(${gx - 1}, $gy)',
      '($gx, ${gy - 1})',
      '(${gx + 1}, ${gy + 1})',
      '(${(gx * 3) ~/ 2}, $gy)',
      '($gx, ${(gy * 3) ~/ 2})',
      '(${gx * 2}, ${gy * 2})',
      '(0, 0)',
      '($gx, 0)',
      '(0, $gy)',
    };
    pool.removeWhere((e) => e == correct);
    final distractors = pool.toList()..shuffle(_random);
    final opts = <String>[correct, ...distractors.take(3)];
    while (opts.length < 4) {
      opts.add('(${gx + opts.length}, ${gy - opts.length})');
    }
    opts.shuffle(_random);
    return opts;
  }

  MathProblem _centroidMcProblem({
    required int ax,
    required int ay,
    required int bx,
    required int by,
    required int cx,
    required int cy,
    String? note,
  }) {
    final sx = ax + bx + cx;
    final sy = ay + by + cy;
    assert(sx % 3 == 0 && sy % 3 == 0);
    final gx = sx ~/ 3;
    final gy = sy ~/ 3;
    final correct = '($gx, $gy)';
    final opts = _centroidMcOptions(gx, gy);
    final idx = opts.indexOf(correct) + 1;
    final stem = note == null
        ? '그림과 같이 △ABC의 꼭짓점이 '
              'A($ax, $ay), B($bx, $by), C($cx, $cy)일 때 '
              '무게중심 G의 좌표는?'
        : note;
    final q = StringBuffer('$stem\n');
    for (var i = 0; i < opts.length; i++) {
      q.writeln('${i + 1}. ${opts[i]}');
    }
    return MathProblem(
      question: q.toString().trimRight(),
      answer: '$idx',
      explanation:
          '무게중심 G = ((x₁+x₂+x₃)/3, (y₁+y₂+y₃)/3)\n'
          '  = (($ax+$bx+$cx)/3, ($ay+$by+$cy)/3)\n'
          '  = ($sx/3, $sy/3) = $correct\n'
          '정답: $idx. $correct',
      geometryExtras: _coordExtras(
        type: 'centroid',
        hi: 'G',
        caption: '△ABC의 무게중심 G의 좌표를 골라',
        coords: ['$ax', '$ay', '$bx', '$by', '$cx', '$cy', '$gx', '$gy'],
        role: GeometryDiagramRole.essential,
      ),
    );
  }

  List<MathProblem> _centroidCoordBasicPool() {
    // 정수 무게중심만 (합이 3의 배수). 객관식 전부.
    final tris = <(int, int, int, int, int, int)>[
      (0, 0, 6, 0, 0, 9),
      (0, 0, 9, 0, 0, 6),
      (2, 2, 8, 2, 5, 8),
      (-3, 0, 3, 0, 0, 6),
      (1, 1, 4, 1, 1, 7),
      (0, 0, 3, 0, 0, 3),
      (0, 0, 6, 0, 3, 6),
      (-3, -3, 3, -3, 0, 6),
      (0, 3, 6, 3, 3, 9),
      (2, 0, 8, 0, 5, 6),
      (-6, 0, 0, 0, -3, 6),
      (0, 0, 12, 0, 0, 6),
      (3, 0, 9, 0, 6, 9),
      (-2, 1, 4, 1, 1, 7),
      (0, 0, 4, 2, 2, 7),
      (1, 0, 7, 0, 4, 6),
      (-2, 0, 4, 0, 1, 9),
      (0, -2, 6, 4, 3, 4),
      (2, -1, 8, 2, 5, 8),
      (-4, 2, 2, 2, -1, 8),
      (3, -3, 9, 3, 6, 9),
      (-1, -2, 5, 4, 2, 7),
      (4, 1, 10, 1, 7, 7),
      (-5, 0, 1, 0, -2, 9),
    ];
    final out = <MathProblem>[];
    for (final t in tris) {
      final (ax, ay, bx, by, cx, cy) = t;
      if ((ax + bx + cx) % 3 != 0 || (ay + by + cy) % 3 != 0) continue;
      out.add(
        _centroidMcProblem(ax: ax, ay: ay, bx: bx, by: by, cx: cx, cy: cy),
      );
    }
    return out;
  }

  List<MathProblem> _centroidCoordAppPool() {
    final tris = <(int, int, int, int, int, int)>[
      (-3, 3, 6, 3, 0, 12),
      (0, -3, 9, 0, 0, 6),
      (2, -2, 8, 4, 5, 7),
      (-6, -3, 3, 0, 0, 6),
      (1, 2, 7, -1, 4, 8),
      (-4, 0, 5, 3, 2, 9),
      (0, 0, 8, 4, 4, 8),
      (-3, -6, 6, 0, 0, 9),
      (3, 3, 9, 6, 6, 12),
      (-6, 3, 3, 6, 0, 12),
      (-5, 2, 4, 5, 1, 8),
      (-2, -4, 7, 2, 1, 8),
      (4, -2, 10, 4, 7, 7),
      (-7, 1, 2, 4, -1, 10),
      (1, -5, 8, 1, 4, 10),
      (-4, -3, 5, 6, 2, 9),
      (2, 4, 11, 1, 5, 10),
      (-8, 0, 1, 6, -2, 9),
      (5, -1, 11, 5, 8, 8),
      (-3, 5, 6, 2, 0, 11),
      (0, -6, 9, 3, 3, 9),
      (-6, 4, 3, 7, 0, 10),
      (4, 0, 10, 6, 7, 6),
      (-5, -2, 4, 4, 1, 10),
      (6, -4, 12, 2, 9, 8),
    ];
    final out = <MathProblem>[];
    for (final t in tris) {
      final (ax, ay, bx, by, cx, cy) = t;
      if ((ax + bx + cx) % 3 != 0 || (ay + by + cy) % 3 != 0) continue;
      out.add(
        _centroidMcProblem(
          ax: ax,
          ay: ay,
          bx: bx,
          by: by,
          cx: cx,
          cy: cy,
          note:
              '좌표평면 위 △ABC의 꼭짓점이 '
              'A($ax, $ay), B($bx, $by), C($cx, $cy)이다. '
              '점 G의 위치로 알맞은 것은?',
        ),
      );
    }
    return out;
  }

  /// markedSides: [m1, b1, px, py, m2, b2Sample]
  /// - m2/b2Sample: 그래프에 그릴 **수직 예시 직선** (정답 방정식의 b와 다를 수 있음)
  GeometryDiagramExtras _perpExtras({
    required String type,
    required String caption,
    required String m1,
    required int b1,
    int? px,
    int? py,
    String m2 = '',
    int? b2Sample,
  }) {
    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.perpendicularLines,
      labels: [type, caption],
      markedSides: [
        m1,
        '$b1',
        px?.toString() ?? '',
        py?.toString() ?? '',
        m2,
        b2Sample?.toString() ?? '',
      ],
      role: GeometryDiagramRole.scaffold,
    );
  }

  String _mStr(int num, int den) {
    if (den == 1) return '$num';
    return '$num/$den';
  }

  String _lineEqText(int mNum, int mDen, int b) {
    // 분수 기울기는 `1/2 x` — `1/2x`는 1/(2x)로 읽힌다.
    if (mNum == 0) return 'y=$b';
    final mx = formatLinearMx(mNum, mDen);
    final bPart = b == 0
        ? ''
        : b > 0
        ? '+$b'
        : '$b';
    return 'y=$mx$bPart';
  }

  (int, int) _perpSlope(int mNum, int mDen) {
    if (mNum == 0) return (0, 1);
    // m₂ = -1/m₁ → (-mDen, mNum) then reduce via reducedFraction when displaying
    return (-mDen, mNum);
  }

  MathProblem _perpSlopeProblem(int mNum, int mDen, int b, {String? expl}) {
    final (pn, pd) = _perpSlope(mNum, mDen);
    final m2s = reducedFraction(pn, pd);
    final bSample = b == 0 ? 2 : 0;
    final m1s = _mStr(mNum, mDen);
    return MathProblem(
      question:
          '그림과 같이 직선 ℓ: ${_lineEqText(mNum, mDen, b)}과 '
          '수직인 직선의 기울기는?',
      answer: m2s,
      explanation: HighGeometryExplanation.build(
        formula:
            '두 직선이 수직 ⇒ m₁m₂ = −1\n'
            'm₂ = −1/m₁  (m₁ ≠ 0)',
        steps: ['주어진 직선의 기울기 m₁=$m1s 확인', 'm₂ = −1/m₁ 계산', '약분하여 m₂=$m2s'],
        solutionSteps:
            expl ??
            '① 주어진 기울기 m₁=$m1s 를 적어.\n'
                '② 수직인 기울기는 뒤집고 부호를 바꿔 → m₂=$m2s.\n'
                '③ 검산: $m1s × $m2s = −1 이면 맞아.',
        tips: ['기울기의 곱이 −1인지 반드시 확인해.', '가로축(기울기 0)과 세로축은 서로 수직이야.'],
        note: '급하게 기울어진 직선에 수직인 직선은 완만하고 부호가 반대야.',
      ),
      geometryExtras: _perpExtras(
        type: 'slope',
        caption: 'ℓ(초록)과 수직인 직선 예시(주황, 점선)',
        m1: m1s,
        b1: b,
        m2: _mStr(pn, pd),
        b2Sample: bSample,
      ),
    );
  }

  List<MathProblem> _perpendicularSlopePool() => [
    _perpSlopeProblem(2, 1, 3),
    _perpSlopeProblem(-1, 1, 4, expl: 'm₁=-1이면 m₂=1 (곱이 -1).'),
    _perpSlopeProblem(3, 1, 0, expl: 'm₁=3 → m₂=-1/3.'),
    _perpSlopeProblem(1, 2, 4, expl: 'm₁=1/2 → m₂=-2.'),
    _perpSlopeProblem(-2, 1, 5, expl: 'm₁=-2 → m₂=1/2.'),
    _perpSlopeProblem(1, 3, 2, expl: 'm₁=1/3 → m₂=-3.'),
    _perpSlopeProblem(1, 1, -2, expl: 'm₁=1 → m₂=-1.'),
    _perpSlopeProblem(-1, 2, 1, expl: 'm₁=-1/2 → m₂=2.'),
    _perpSlopeProblem(4, 1, 1, expl: 'm₁=4 → m₂=-1/4.'),
    _perpSlopeProblem(2, 3, 0, expl: 'm₁=2/3 → m₂=-3/2.'),
    _perpSlopeProblem(-3, 1, 2, expl: 'm₁=-3 → m₂=1/3.'),
    _perpSlopeProblem(3, 2, -1, expl: 'm₁=3/2 → m₂=-2/3.'),
  ];

  /// 수직 직선 방정식 4지 선다 — 보기는 y= 형태
  List<String> _perpEqMcOptions({
    required int m2n,
    required int m2d,
    required int b2,
    required int m1n,
    required int m1Den,
    required int b1,
  }) {
    final correct = _lineEqText(m2n, m2d, b2);
    final pool = <String>{
      correct,
      _lineEqText(m2n, m2d, b2 + 1),
      _lineEqText(m2n, m2d, b2 - 1),
      _lineEqText(m2n, m2d, b2 + 2),
      _lineEqText(m1n, m1Den, b2),
      _lineEqText(m1n, m1Den, b1),
      _lineEqText(-m2n, m2d, b2),
      if (m2n != 0) _lineEqText(m2d, m2n.abs(), b2),
      _lineEqText(m2n, m2d, 0),
    };
    pool.remove(correct);
    final distractors = pool.toList()..shuffle(_random);
    final opts = <String>[correct, ...distractors.take(3)];
    var pad = 3;
    while (opts.length < 4) {
      final fb = _lineEqText(m2n, m2d, b2 + pad);
      pad++;
      if (!opts.contains(fb)) opts.add(fb);
    }
    opts.shuffle(_random);
    return opts;
  }

  MathProblem _perpEquationMcProblem({
    required int m1Num,
    required int m1Den,
    required int b1,
    required int px,
    required int py,
  }) {
    final (m2n, m2d) = _perpSlope(m1Num, m1Den);
    final b2Num = py * m2d - m2n * px;
    assert(b2Num % m2d == 0, '정수 y절편 필요: m1=$m1Num/$m1Den P($px,$py)');
    final b2 = b2Num ~/ m2d;
    final m2s = reducedFraction(m2n, m2d);
    final eq = _lineEqText(m2n, m2d, b2);
    final opts = _perpEqMcOptions(
      m2n: m2n,
      m2d: m2d,
      b2: b2,
      m1n: m1Num,
      m1Den: m1Den,
      b1: b1,
    );
    final idx = opts.indexOf(eq) + 1;
    final q = StringBuffer(
      '그림과 같이 직선 ℓ: ${_lineEqText(m1Num, m1Den, b1)}과 수직이고\n'
      '점 P($px, $py)를 지나는 직선의 방정식은?\n',
    );
    for (var i = 0; i < opts.length; i++) {
      q.writeln('${i + 1}. ${opts[i]}');
    }
    final bSample = b2 + (b2 >= 0 ? 2 : -2);
    final m1s = _mStr(m1Num, m1Den);
    return MathProblem(
      question: q.toString().trimRight(),
      answer: '$idx',
      explanation: HighGeometryExplanation.build(
        formula:
            '두 직선이 수직 ⇒ m₁m₂ = −1\n'
            'm₂ = −1/m₁  (m₁ ≠ 0)\n'
            '점 P를 지나면 y−y₁ = m₂(x−x₁)',
        steps: [
          'ℓ의 기울기 m₁=$m1s 확인',
          '수직 기울기 m₂=$m2s',
          '점 P($px, $py)를 넣어 b를 구한다',
        ],
        solutionSteps:
            '① ℓ의 기울기 m₁=$m1s 이야.\n'
            '② 수직인 기울기는 m₂=$m2s 이야. 검산: m₁·m₂=−1.\n'
            '③ 점 P($px, $py)를 넣으면 $py = ($m2s)·$px + b → b=$b2.\n'
            '④ 방정식은 $eq 이야.',
        tips: ['기울기의 곱이 −1인지 검산해.', '가로축(기울기 0)과 세로축(기울기 없음)은 서로 수직이야.'],
      ),
      geometryExtras: _perpExtras(
        type: 'equation',
        caption: 'ℓ(초록) · P · 수직 기울기 예시(주황 점선)',
        m1: _mStr(m1Num, m1Den),
        b1: b1,
        px: px,
        py: py,
        m2: _mStr(m2n, m2d),
        b2Sample: bSample,
      ),
    );
  }

  List<MathProblem> _perpendicularEquationMcPool() {
    final specs = <(int, int, int, int, int)>[
      (1, 2, 1, 4, 3),
      (-1, 1, 5, 2, 1),
      (1, 3, 2, 6, 4),
      (1, 2, -1, 1, 5),
      (-1, 2, 4, 0, 2),
      (1, 3, 0, 1, 4),
      (1, 1, -3, 2, 0),
      (1, 2, 6, 3, 1),
      (1, 4, 0, 4, 2),
      (1, 3, 1, 2, 5),
      (1, 2, 1, 5, 2),
      (-1, 3, 2, 3, 1),
      (2, 1, 0, 1, 3),
      (3, 1, 1, 2, 4),
      (-2, 1, 3, 0, 1),
      (1, 1, 2, 3, 5),
      (2, 3, 0, 3, 2),
      (-3, 2, 1, 2, 0),
      (1, 5, 0, 5, 1),
      (4, 1, -2, 1, 2),
    ];
    final out = <MathProblem>[];
    for (final (m1n, m1d, b1, px, py) in specs) {
      final (m2n, m2d) = _perpSlope(m1n, m1d);
      final b2Num = py * m2d - m2n * px;
      if (m2d == 0 || b2Num % m2d != 0) continue;
      out.add(
        _perpEquationMcProblem(m1Num: m1n, m1Den: m1d, b1: b1, px: px, py: py),
      );
    }
    return out;
  }

  /// d = |ax+by+c| / √(a²+b²) 를 수식 표현으로 정리
  String _pointLineDistLabel(int num, int denomSq) {
    if (num == 0) return '0';
    // d = num / √denomSq = √(num² / denomSq)
    var n2 = num * num;
    var den = denomSq;
    final g = gcd(n2, den);
    n2 ~/= g;
    den ~/= g;

    if (den == 1) {
      return _formatSimplifiedSqrt(n2);
    }

    // √(n2/den) = √(n2·den) / den
    final numRad = _formatSimplifiedSqrt(n2 * den);
    if (!numRad.contains('√')) {
      final n = int.parse(numRad);
      final gg = gcd(n, den);
      final nn = n ~/ gg;
      final dd = den ~/ gg;
      if (dd == 1) return '$nn';
      return '($nn)/($dd)';
    }
    final m = RegExp(r'^(?:(\d+))?√(\d+)$').firstMatch(numRad);
    if (m == null) return numRad;
    final coeff = int.tryParse(m.group(1) ?? '1') ?? 1;
    final under = int.parse(m.group(2)!);
    final gg = gcd(coeff, den);
    final c2 = coeff ~/ gg;
    final d2 = den ~/ gg;
    final radPart = c2 == 1 ? '√$under' : '$c2√$under';
    if (d2 == 1) return radPart;
    return '($radPart)/($d2)';
  }

  /// √n 을 a√b (b는 제곱인수 없음) 또는 정수로
  String _formatSimplifiedSqrt(int n) {
    if (n <= 0) return '0';
    var coeff = 1;
    var rest = n;
    for (var i = 2; i * i <= rest; i++) {
      while (rest % (i * i) == 0) {
        rest ~/= i * i;
        coeff *= i;
      }
    }
    if (rest == 1) return '$coeff';
    if (coeff == 1) return '√$rest';
    return '$coeff√$rest';
  }

  int _distNum(int a, int b, int c, int x, int y) => (a * x + b * y + c).abs();

  String _formatGeneralLine(int a, int b, int c) {
    final parts = <String>[];
    if (a != 0)
      parts.add(
        a == 1
            ? 'x'
            : a == -1
            ? '-x'
            : '$a x',
      );
    if (b != 0) {
      final t = b == 1
          ? 'y'
          : b == -1
          ? '-y'
          : '$b y';
      parts.add(b > 0 && parts.isNotEmpty ? '+ $t' : t);
    }
    if (c != 0) {
      parts.add(c > 0 ? '+ $c' : '$c');
    }
    return '${parts.join(' ')} = 0'.replaceAll('+ -', '- ');
  }

  List<String> _distMcPool(String correct) {
    final bare = correct.replaceAll('(', '').replaceAll(')', '');
    final n = int.tryParse(bare);
    if (n != null) {
      return ['${n + 1}', '${n - 1}', '${n + 2}', '${n - 2}', '${n + 3}'];
    }
    final coeffRad = RegExp(r'^(\d+)√(\d+)$').firstMatch(bare);
    if (coeffRad != null) {
      final a = int.parse(coeffRad.group(1)!);
      final b = int.parse(coeffRad.group(2)!);
      // 미정리 √(a²b) 는 보기로 쓸 수 있으나, 완전제곱 근호(√1,√4,√9…)는 금지
      final unsimplified = a * a * b;
      final unsimplifiedLabel = _isPerfectSquare(unsimplified)
          ? _formatSimplifiedSqrt(unsimplified + b) // 완전제곱이면 다른 값
          : '√$unsimplified';
      return [
        unsimplifiedLabel,
        '${a + 1}√$b',
        _formatASqrtB(a, b + 1),
        '√$b',
        '${a * b}',
        '$a',
        _formatSimplifiedSqrt(a * a * b + 4),
      ];
    }
    final m = RegExp(r'^√(\d+)$').firstMatch(bare);
    if (m != null) {
      final sq = int.parse(m.group(1)!);
      return [
        _formatSimplifiedSqrt(sq * 4),
        _formatSimplifiedSqrt(sq * 2),
        _formatSimplifiedSqrt(sq + 1),
        _formatSimplifiedSqrt(sq + 4),
        _formatASqrtB(2, sq),
      ];
    }
    final frac = RegExp(r'^(?:(\d+))?√(\d+)/(\d+)$').firstMatch(bare);
    if (frac != null) {
      final a = int.tryParse(frac.group(1) ?? '1') ?? 1;
      final b = int.parse(frac.group(2)!);
      final den = int.parse(frac.group(3)!);
      final rad = a == 1 ? '√$b' : '$a√$b';
      return [
        rad,
        '($rad)/(${den + 1})',
        a == 1 ? '(2√$b)/($den)' : '(√$b)/($den)',
        '√$b',
        '$den',
        _formatSimplifiedSqrt(a * a * b),
      ];
    }
    return ['1', '2', '√2', '√3', '√5', '2√2', '3√2'];
  }

  /// a·√b 를 완전제곱 인수 정리한 표기 (a>0)
  String _formatASqrtB(int a, int b) {
    if (a <= 0 || b <= 0) return '0';
    return _formatSimplifiedSqrt(a * a * b);
  }

  bool _isPerfectSquare(int n) {
    if (n < 0) return false;
    final r = sqrt(n.toDouble()).round();
    return r * r == n;
  }

  List<String> _distinctMc4(String correct, List<String> pool) {
    final seen = <String>{correct};
    final out = <String>[correct];
    for (final c in pool) {
      final t = c.trim();
      if (t.isEmpty || seen.contains(t)) continue;
      seen.add(t);
      out.add(t);
      if (out.length == 4) break;
    }
    var n = 1;
    while (out.length < 4) {
      final fb = (int.tryParse(correct) ?? 3) + n;
      final s = fb.toString();
      if (!seen.contains(s)) {
        seen.add(s);
        out.add(s);
      }
      n++;
    }
    return out;
  }

  MathProblem _pointLineDistMc({
    required String stem,
    required String correct,
    required String explanation,
    required GeometryDiagramExtras extras,
    List<String>? distractors,
  }) {
    final opts = _distinctMc4(correct, distractors ?? _distMcPool(correct))
      ..shuffle(Random(correct.hashCode));
    final idx = opts.indexOf(correct) + 1;
    final q = StringBuffer()..writeln(stem);
    for (var i = 0; i < opts.length; i++) {
      q.writeln('${i + 1}. ${opts[i]}');
    }
    return MathProblem(
      question: q.toString().trim(),
      answer: '$idx',
      explanation: explanation,
      geometryExtras: extras,
    );
  }

  GeometryDiagramExtras _pldExtras({
    required String type,
    required String caption,
    required List<String> sides,
  }) {
    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.pointLineDistance,
      labels: [type, caption],
      markedSides: sides,
      role: GeometryDiagramRole.scaffold,
    );
  }

  MathProblem _pldGeneral({
    required int a,
    required int b,
    required int c,
    required int x,
    required int y,
  }) {
    final num = _distNum(a, b, c, x, y);
    final denomSq = a * a + b * b;
    final ans = _pointLineDistLabel(num, denomSq);
    final denLabel = _formatSimplifiedSqrt(denomSq);
    final line = _formatGeneralLine(a, b, c);
    return _pointLineDistMc(
      stem: '그림과 같이 직선 ℓ: $line 위의 점 P($x, $y)에서 직선 ℓ까지의 거리는?',
      correct: ans,
      explanation:
          '【공식】d = |ax+by+c| / √(a²+b²)\n'
          '|$a×$x+$b×$y+$c| / $denLabel = $num / $denLabel\n'
          '→ 정리: $ans\n'
          '※ 완전제곱 근호는 정수로 정리해. (루트 4→2, 루트 9→3)',
      extras: _pldExtras(
        type: 'general',
        caption: '일반형 ax+by+c=0 · 점–직선 거리',
        sides: ['$a', '$b', '$c', '$x', '$y'],
      ),
    );
  }

  MathProblem _pldSlope({
    required int m,
    required int b,
    required int x,
    required int y,
  }) {
    final num = _distNum(m, -1, b, x, y);
    final denomSq = m * m + 1;
    final ans = _pointLineDistLabel(num, denomSq);
    final denLabel = _formatSimplifiedSqrt(denomSq);
    final bStr = b == 0
        ? ''
        : b > 0
        ? '+$b'
        : '$b';
    return _pointLineDistMc(
      stem:
          '그림과 같이 직선 ℓ: y=${m == 1
              ? ''
              : m == -1
              ? '-'
              : '$m'}x$bStr 위의 '
          '점 P($x, $y)에서 직선 ℓ까지의 거리는?',
      correct: ans,
      explanation:
          '【공식】y=ax+b → ax−y+b=0\n'
          'd = |ax−y+b| / √(a²+1) = |$m×$x−$y+$b| / $denLabel = $ans',
      extras: _pldExtras(
        type: 'slope',
        caption: 'y=ax+b · 점–직선 거리',
        sides: ['$m', '$b', '$x', '$y'],
      ),
    );
  }

  List<MathProblem> _pointLineDistancePool() => [
    // 유형1: ax+by+c=0
    _pldGeneral(a: 1, b: 1, c: -2, x: 0, y: 0),
    _pldGeneral(a: 1, b: -1, c: 0, x: 2, y: 0),
    _pldGeneral(a: 1, b: 1, c: -6, x: 3, y: 3),
    _pldGeneral(a: 1, b: 1, c: -4, x: 4, y: 0),
    _pldGeneral(a: 1, b: 0, c: -3, x: 5, y: 2),
    _pldGeneral(a: 0, b: 1, c: 2, x: 1, y: -2),
    _pldGeneral(a: 1, b: 1, c: 2, x: 1, y: 1),
    _pldGeneral(a: 1, b: 1, c: -1, x: 2, y: 3),
    _pldGeneral(a: 2, b: 2, c: 4, x: 0, y: 0),
    _pldGeneral(a: 1, b: 1, c: -8, x: 2, y: 2),
    // 유형2: y=ax+b
    _pldSlope(m: 1, b: 2, x: 0, y: 0),
    _pldSlope(m: 1, b: 2, x: 2, y: 0),
    _pldSlope(m: -1, b: 4, x: 0, y: 0),
    _pldSlope(m: 1, b: 0, x: 0, y: 2),
    _pldSlope(m: 0, b: 5, x: 2, y: 3),
    _pldSlope(m: 2, b: -4, x: 0, y: 0),
    _pldSlope(m: -2, b: 6, x: 0, y: 0),
    _pldSlope(m: 1, b: -1, x: 0, y: 1),
    _pldSlope(m: 2, b: 0, x: 0, y: 2),
    _pldSlope(m: -1, b: 2, x: 4, y: 0),
    // 유형3: 거리 → 미지수
    _pointLineDistMc(
      stem: '직선 ℓ: x + y + c = 0 위의 점 P(1, 1)에서 ℓ까지의 거리가 0일 때 c는?',
      correct: '-2',
      explanation: '|1+1+c|/√2=0 → c=-2.',
      extras: _pldExtras(
        type: 'inverse',
        caption: '거리 조건 → c 구하기',
        sides: ['1', '1', 'c', '1', '1'],
      ),
      distractors: ['0', '2', '-4', '4'],
    ),
    _pointLineDistMc(
      stem: '직선 ℓ: x + y − 6 = 0 위의 점 P(k, 0)에서 ℓ까지의 거리가 √2일 때 k는? (k > 4)',
      correct: '8',
      explanation: '|k−6|/√2=√2 → |k−6|=2 → k=8 (k>4).',
      extras: _pldExtras(
        type: 'inverse',
        caption: '거리 = √2 → k 구하기',
        sides: ['1', '1', '-6', 'k', '0'],
      ),
      distractors: ['4', '6', '10', '2'],
    ),
    _pointLineDistMc(
      stem: '직선 ℓ: x = 4 위의 점 P(k, 2)에서 ℓ까지의 거리가 1일 때 k는?',
      correct: '3',
      explanation: 'x=4→1·x−4=0. |k−4|=1 → k=3 또는 5. (작은 값 중 작은 값)',
      extras: _pldExtras(
        type: 'inverse',
        caption: '수직선 → k 구하기',
        sides: ['1', '0', '-4', 'k', '2'],
      ),
      distractors: ['5', '4', '2', '6'],
    ),
    _pointLineDistMc(
      stem: '직선 ℓ: y = 5 위의 점 P(2, k)에서 ℓ까지의 거리가 2일 때 k는? (k < 5)',
      correct: '3',
      explanation: '|k−5|=2 → k=3 또는 7. k<5이므로 k=3.',
      extras: _pldExtras(
        type: 'inverse',
        caption: '수평선 → k 구하기',
        sides: ['0', '1', '-5', '2', 'k'],
      ),
      distractors: ['7', '5', '1', '9'],
    ),
    _pointLineDistMc(
      stem: '직선 ℓ: y = x + b 위의 점 P(0, 0)에서 ℓ까지의 거리가 0일 때 b는?',
      correct: '0',
      explanation: '원점이 직선 위 → 0=0+b → b=0.',
      extras: _pldExtras(
        type: 'inverse',
        caption: '거리 0 → b 구하기',
        sides: ['1', 'b', '0', '0'],
      ),
      distractors: ['1', '-1', '2', '-2'],
    ),
    _pointLineDistMc(
      stem: '직선 ℓ: y = −x + b 위의 점 P(0, 0)에서 ℓ까지의 거리가 √2이고 b > 0일 때 b는?',
      correct: '2',
      explanation: '|b|/√2=√2 → |b|=2 → b=2 (b>0).',
      extras: _pldExtras(
        type: 'inverse',
        caption: '거리 √2 → b 구하기',
        sides: ['-1', 'b', '0', '0'],
      ),
      distractors: ['-2', '1', '4', '√2'],
    ),
    _pointLineDistMc(
      stem: '직선 ℓ: x − y + c = 0 위의 점 P(3, 5)에서 ℓ까지의 거리가 √2일 때 c는? (c > 0)',
      correct: '4',
      explanation: '|3−5+c|/√2=√2 → |-2+c|=2 → c=0 또는 4. c>0이므로 c=4.',
      extras: _pldExtras(
        type: 'inverse',
        caption: '거리 √2 → c 구하기',
        sides: ['1', '-1', 'c', '3', '5'],
      ),
      distractors: ['0', '-4', '2', '-2'],
    ),
    _pointLineDistMc(
      stem: '직선 ℓ: y = 2x + b 위의 점 P(1, 3)에서 ℓ까지의 거리가 0일 때 b는?',
      correct: '1',
      explanation: '점이 직선 위 → 3=2×1+b → b=1.',
      extras: _pldExtras(
        type: 'inverse',
        caption: '거리 0 → b 구하기',
        sides: ['2', 'b', '1', '3'],
      ),
      distractors: ['0', '2', '3', '-1'],
    ),
    _pointLineDistMc(
      stem: '직선 ℓ: x + y + c = 0 위의 점 P(0, 0)에서 ℓ까지의 거리가 2이고 c > 0일 때 c는?',
      correct: '2√2',
      explanation: '|c|/√2=2 → c=2√2 (c>0).',
      extras: _pldExtras(
        type: 'inverse',
        caption: '거리 2 → c 구하기',
        sides: ['1', '1', 'c', '0', '0'],
      ),
      distractors: ['2', '4', '√2', '4√2'],
    ),
    _pointLineDistMc(
      stem: '직선 ℓ: y = x + b 위의 점 P(2, 0)에서 ℓ까지의 거리가 √2일 때 b는? (b ≥ 0)',
      correct: '0',
      explanation: '|2−0+b|/√2=√2 → |2+b|=2 → b=0 또는 -4. b≥0이므로 b=0.',
      extras: _pldExtras(
        type: 'inverse',
        caption: '거리 √2 → b',
        sides: ['1', 'b', '2', '0'],
      ),
      distractors: ['-4', '2', '4', '-2'],
    ),
  ];

  /// [cx],[cy],[r] — 좌표평면 도형과 1:1 연동 (실수 r 가능).
  GeometryDiagramExtras _circleExtras({
    required String type,
    required String caption,
    required num cx,
    required num cy,
    required num r,
  }) {
    String n(num v) {
      if (v is int || v == v.roundToDouble()) return '${v.round()}';
      final s = v.toStringAsFixed(3);
      return s.replaceFirst(RegExp(r'\.?0+$'), '');
    }

    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.circleEquation,
      labels: [type, caption],
      markedSides: [n(cx), n(cy), n(r)],
      role: GeometryDiagramRole.scaffold,
    );
  }

  MathProblem _geoMc4({
    required String stem,
    required String correct,
    required String explanation,
    required GeometryDiagramExtras extras,
    List<String>? distractors,
  }) => _pointLineDistMc(
    stem: stem,
    correct: correct,
    explanation: explanation,
    extras: extras,
    distractors: distractors,
  );

  /// H-GEO-40: 표준형 (x−a)²+(y−b)²=r² → 중심·반지름 읽기
  List<MathProblem> _circleStandardPool() => [
    _geoMc4(
      stem: '원 (x-2)²+(y+3)²=16 의 중심 좌표는?',
      correct: '(2, -3)',
      explanation:
          '표준형 (x-a)²+(y-b)²=r² → 중심 (a,b).\n'
          '(x-2)²+(y-(-3))²=16 → 중심 (2, -3).',
      extras: _circleExtras(
        type: 'standard',
        caption: '표준형 → 중심',
        cx: 2,
        cy: -3,
        r: 4,
      ),
      distractors: const ['(2, 3)', '(-2, -3)', '(-2, 3)'],
    ),
    _geoMc4(
      stem: '원 (x+1)²+(y-4)²=9 의 반지름의 길이는?',
      correct: '3',
      explanation: 'r²=9 → r=3 (r>0). 중심은 (-1, 4).',
      extras: _circleExtras(
        type: 'standard',
        caption: '표준형 → 반지름',
        cx: -1,
        cy: 4,
        r: 3,
      ),
      distractors: const ['9', '√3', '6'],
    ),
    _geoMc4(
      stem: '원 x²+(y-2)²=25 의 중심 좌표는?',
      correct: '(0, 2)',
      explanation: 'x²=(x-0)² → 중심 (0, 2), r=5.',
      extras: _circleExtras(
        type: 'standard',
        caption: '중심',
        cx: 0,
        cy: 2,
        r: 5,
      ),
      distractors: const ['(0, -2)', '(2, 0)', '(0, 5)'],
    ),
    _geoMc4(
      stem: '원 (x-3)²+y²=4 의 반지름은?',
      correct: '2',
      explanation: 'r²=4 → r=2. 중심 (3, 0).',
      extras: _circleExtras(
        type: 'standard',
        caption: '반지름',
        cx: 3,
        cy: 0,
        r: 2,
      ),
      distractors: const ['4', '√2', '8'],
    ),
    _geoMc4(
      stem: '원 (x-4)²+(y+1)²=36 의 중심은?',
      correct: '(4, -1)',
      explanation: '(x-4)²+(y-(-1))²=36 → 중심 (4, -1), r=6.',
      extras: _circleExtras(
        type: 'standard',
        caption: '중심',
        cx: 4,
        cy: -1,
        r: 6,
      ),
      distractors: const ['(4, 1)', '(-4, -1)', '(6, 0)'],
    ),
    _geoMc4(
      stem: '원 (x+2)²+(y+5)²=49 의 반지름의 길이는?',
      correct: '7',
      explanation: 'r²=49 → r=7. 중심 (-2, -5).',
      extras: _circleExtras(
        type: 'standard',
        caption: '반지름',
        cx: -2,
        cy: -5,
        r: 7,
      ),
      distractors: const ['49', '√7', '14'],
    ),
    _geoMc4(
      stem: '원 (x-1)²+(y-1)²=8 의 반지름은?',
      correct: '2√2',
      explanation: 'r²=8 → r=√8=2√2 (완전제곱 인수 4를 밖으로).',
      extras: _circleExtras(
        type: 'standard',
        caption: 'r=√8=2√2',
        cx: 1,
        cy: 1,
        r: sqrt(8),
      ),
      distractors: const ['8', '√2', '4'],
    ),
    _geoMc4(
      stem: '원 x²+y²=16 의 중심 좌표는?',
      correct: '(0, 0)',
      explanation: 'x²+y²=r² → 중심 원점 (0,0), r=4.',
      extras: _circleExtras(
        type: 'standard',
        caption: '원점 중심',
        cx: 0,
        cy: 0,
        r: 4,
      ),
      distractors: const ['(4, 0)', '(0, 4)', '(1, 1)'],
    ),
    _geoMc4(
      stem: '원 (x+3)²+y²=25 의 중심과 반지름을 바르게 짝지은 것은?',
      correct: '중심 (-3, 0), r=5',
      explanation: '중심 (-3, 0), r²=25 → r=5.',
      extras: _circleExtras(
        type: 'standard',
        caption: '중심·r 쌍',
        cx: -3,
        cy: 0,
        r: 5,
      ),
      distractors: const [
        '중심 (3, 0), r=5',
        '중심 (-3, 0), r=25',
        '중심 (0, -3), r=5',
      ],
    ),
    _geoMc4(
      stem: '원 (x-5)²+(y-2)²=1 의 반지름의 길이는?',
      correct: '1',
      explanation: 'r²=1 → r=1.',
      extras: _circleExtras(
        type: 'standard',
        caption: '단위 반지름',
        cx: 5,
        cy: 2,
        r: 1,
      ),
      // √1(=1) 같은 완전제곱 근호는 보기에 쓰지 않음
      distractors: const ['1/2', '0', '5'],
    ),
  ];

  /// H-GEO-41: 중심·반지름 → 표준형 방정식 쓰기
  List<MathProblem> _circleReversePool() => [
    _geoMc4(
      stem: '중심 (1, -2), 반지름 5인 원의 방정식은?',
      correct: '(x-1)²+(y+2)²=25',
      explanation:
          '(x-a)²+(y-b)²=r², a=1, b=-2, r=5\n'
          '→ (x-1)²+(y-(-2))²=25 → (x-1)²+(y+2)²=25.',
      extras: _circleExtras(
        type: 'reverse',
        caption: '중심·r → 방정식',
        cx: 1,
        cy: -2,
        r: 5,
      ),
      distractors: const [
        '(x+1)²+(y-2)²=25',
        '(x-1)²+(y-2)²=25',
        '(x-1)²+(y+2)²=5',
      ],
    ),
    _geoMc4(
      stem: '중심 (-2, 3), 반지름 4인 원의 방정식은?',
      correct: '(x+2)²+(y-3)²=16',
      explanation: 'a=-2, b=3, r=4 → (x+2)²+(y-3)²=16.',
      extras: _circleExtras(
        type: 'reverse',
        caption: '부호 주의',
        cx: -2,
        cy: 3,
        r: 4,
      ),
      distractors: const [
        '(x-2)²+(y+3)²=16',
        '(x+2)²+(y+3)²=16',
        '(x+2)²+(y-3)²=4',
      ],
    ),
    _geoMc4(
      stem: '중심 (0, 0), 반지름 √7인 원의 방정식은?',
      correct: 'x²+y²=7',
      explanation: 'x²+y²=r²=7. (√7)²=7.',
      extras: _circleExtras(
        type: 'reverse',
        caption: '원점 중심',
        cx: 0,
        cy: 0,
        r: sqrt(7),
      ),
      distractors: const ['x²+y²=√7', '(x-1)²+y²=7', 'x²+(y-1)²=7'],
    ),
    _geoMc4(
      stem: '중심 (3, 0), 반지름 2인 원의 방정식은?',
      correct: '(x-3)²+y²=4',
      explanation: 'a=3, b=0, r=2 → (x-3)²+y²=4.',
      extras: _circleExtras(
        type: 'reverse',
        caption: 'x축 위 중심',
        cx: 3,
        cy: 0,
        r: 2,
      ),
      distractors: const ['(x+3)²+y²=4', '(x-3)²+y²=2', 'x²+(y-3)²=4'],
    ),
    _geoMc4(
      stem: '중심 (0, -4), 반지름 6인 원의 방정식은?',
      correct: 'x²+(y+4)²=36',
      explanation: 'a=0, b=-4, r=6 → x²+(y+4)²=36.',
      extras: _circleExtras(
        type: 'reverse',
        caption: 'y축 위 중심',
        cx: 0,
        cy: -4,
        r: 6,
      ),
      distractors: const ['x²+(y-4)²=36', '(x+4)²+y²=36', 'x²+(y+4)²=6'],
    ),
    _geoMc4(
      stem: '중심 (-1, -1), 반지름 √5인 원의 방정식은?',
      correct: '(x+1)²+(y+1)²=5',
      explanation: 'a=b=-1, r²=5 → (x+1)²+(y+1)²=5.',
      extras: _circleExtras(
        type: 'reverse',
        caption: '제3사분면 중심',
        cx: -1,
        cy: -1,
        r: sqrt(5),
      ),
      distractors: const [
        '(x-1)²+(y-1)²=5',
        '(x+1)²+(y+1)²=√5',
        '(x+1)²+(y-1)²=5',
      ],
    ),
    _geoMc4(
      stem: '중심 (4, 5), 반지름 1인 원의 방정식은?',
      correct: '(x-4)²+(y-5)²=1',
      explanation: 'a=4, b=5, r=1 → (x-4)²+(y-5)²=1.',
      extras: _circleExtras(
        type: 'reverse',
        caption: 'r=1',
        cx: 4,
        cy: 5,
        r: 1,
      ),
      distractors: const [
        '(x+4)²+(y+5)²=1',
        '(x-4)²+(y-5)²=√2',
        '(x-5)²+(y-4)²=1',
      ],
    ),
    _geoMc4(
      stem: '중심 (2, -3), 반지름 3인 원의 방정식은?',
      correct: '(x-2)²+(y+3)²=9',
      explanation: 'a=2, b=-3, r=3 → (x-2)²+(y+3)²=9.',
      extras: _circleExtras(
        type: 'reverse',
        caption: '방정식 작성',
        cx: 2,
        cy: -3,
        r: 3,
      ),
      distractors: const [
        '(x+2)²+(y-3)²=9',
        '(x-2)²+(y-3)²=9',
        '(x-2)²+(y+3)²=3',
      ],
    ),
    _geoMc4(
      stem: '중심 (-5, 2), 반지름 √10인 원의 방정식은?',
      correct: '(x+5)²+(y-2)²=10',
      explanation: 'a=-5, b=2, r²=10 → (x+5)²+(y-2)²=10.',
      extras: _circleExtras(
        type: 'reverse',
        caption: 'r=√10',
        cx: -5,
        cy: 2,
        r: sqrt(10),
      ),
      distractors: const [
        '(x-5)²+(y+2)²=10',
        '(x+5)²+(y-2)²=√10',
        '(x+5)²+(y+2)²=10',
      ],
    ),
    _geoMc4(
      stem: '원점 (0,0)을 중심으로 하고 점 (3, 4)를 지나는 원의 방정식은?',
      correct: 'x²+y²=25',
      explanation: 'r²=3²+4²=25 → x²+y²=25.',
      extras: _circleExtras(
        type: 'origin',
        caption: '원점 중심 · 점 (3,4)',
        cx: 0,
        cy: 0,
        r: 5,
      ),
      distractors: const ['x²+y²=7', '(x-3)²+(y-4)²=25', 'x²+y²=5'],
    ),
    // 원점·축 통과 (방정식 작성)
    _geoMc4(
      stem: '중심 (3, 4)이고 원점을 지나는 원의 방정식은?',
      correct: '(x-3)²+(y-4)²=25',
      explanation:
          '원점 통과 → r² = 3²+4² = 25.\n'
          '(x-3)²+(y-4)²=25.',
      extras: _circleExtras(
        type: 'origin',
        caption: '원점 통과 · r²=a²+b²',
        cx: 3,
        cy: 4,
        r: 5,
      ),
      distractors: const [
        '(x-3)²+(y-4)²=7',
        '(x+3)²+(y+4)²=25',
        '(x-3)²+(y-4)²=5',
      ],
    ),
    _geoMc4(
      stem: '중심 (-2, 3)이고 원점을 지나는 원의 방정식은?',
      correct: '(x+2)²+(y-3)²=13',
      explanation: 'r² = (-2)²+3² = 13 → (x+2)²+(y-3)²=13.',
      extras: _circleExtras(
        type: 'origin',
        caption: '원점 통과',
        cx: -2,
        cy: 3,
        r: sqrt(13),
      ),
      distractors: const [
        '(x-2)²+(y+3)²=13',
        '(x+2)²+(y-3)²=5',
        '(x+2)²+(y-3)²=√13',
      ],
    ),
    _geoMc4(
      stem: '중심 (4, 0)이고 x축 위의 점 (1, 0)을 지나는 원의 방정식은?',
      correct: '(x-4)²+y²=9',
      explanation: 'r = |4−1| = 3 (같은 x축 위) → (x-4)²+y²=9.',
      extras: _circleExtras(
        type: 'axis_x',
        caption: 'x축 점 통과',
        cx: 4,
        cy: 0,
        r: 3,
      ),
      distractors: const ['(x-4)²+y²=1', '(x-4)²+y²=16', 'x²+(y-4)²=9'],
    ),
    _geoMc4(
      stem: '중심 (0, 3)이고 y축 위의 점 (0, -1)을 지나는 원의 방정식은?',
      correct: 'x²+(y-3)²=16',
      explanation: 'r = |3−(−1)| = 4 → x²+(y-3)²=16.',
      extras: _circleExtras(
        type: 'axis_y',
        caption: 'y축 점 통과',
        cx: 0,
        cy: 3,
        r: 4,
      ),
      distractors: const ['x²+(y-3)²=4', 'x²+(y-3)²=2', '(x-3)²+y²=16'],
    ),
    _geoMc4(
      stem: '중심 (2, -1)이고 x축을 지나는(x축과 만나는) 원의 방정식 중 r이 최소인 것은?',
      correct: '(x-2)²+(y+1)²=1',
      explanation: 'x축과 만나려면 r ≥ |b| = 1. 최소 r=1 → (x-2)²+(y+1)²=1.',
      extras: _circleExtras(
        type: 'axis_x',
        caption: 'x축 만남 최소 r',
        cx: 2,
        cy: -1,
        r: 1,
      ),
      distractors: const [
        '(x-2)²+(y+1)²=4',
        '(x-2)²+(y+1)²=5',
        '(x-2)²+(y-1)²=1',
      ],
    ),
    _geoMc4(
      stem: '중심 (3, 4)이고 y축을 지나는 원 중 반지름이 가장 작은 원의 방정식은?',
      correct: '(x-3)²+(y-4)²=9',
      explanation: 'y축과 만나려면 r ≥ |a| = 3. 최소 r=3 → (x-3)²+(y-4)²=9.',
      extras: _circleExtras(
        type: 'axis_y',
        caption: 'y축 만남 최소 r',
        cx: 3,
        cy: 4,
        r: 3,
      ),
      distractors: const [
        '(x-3)²+(y-4)²=16',
        '(x-3)²+(y-4)²=25',
        '(x-3)²+(y-4)²=4',
      ],
    ),
  ];

  /// H-GEO-42: 전개형 x²+y²+Dx+Ey+F=0 → 완전제곱·표준형
  List<MathProblem> _circleExpandedPool() => [
    _geoMc4(
      stem: 'x²+y²-4x+6y-3=0 을 표준형으로 고친 뒤 중심은?',
      correct: '(2, -3)',
      explanation:
          '(x-2)²+(y+3)²=4+9+3=16 → 중심 (2, -3), r=4.\n'
          '공식: 중심 (-D/2, -E/2) = (2, -3).',
      extras: _circleExtras(
        type: 'expanded',
        caption: '전개형 → 중심',
        cx: 2,
        cy: -3,
        r: 4,
      ),
      distractors: const ['(2, 3)', '(-2, -3)', '(4, 6)'],
    ),
    _geoMc4(
      stem: 'x²+y²+2x-4y-4=0 의 반지름은?',
      correct: '3',
      explanation: '(x+1)²+(y-2)²=1+4+4=9 → r=3.',
      extras: _circleExtras(
        type: 'expanded',
        caption: '전개형 → r',
        cx: -1,
        cy: 2,
        r: 3,
      ),
      distractors: const ['9', '√3', '4'],
    ),
    _geoMc4(
      stem: 'x²+y²-6x+8y+9=0 의 중심 좌표는?',
      correct: '(3, -4)',
      explanation: '(x-3)²+(y+4)²=9+16-9=16 → 중심 (3, -4).',
      extras: _circleExtras(
        type: 'expanded',
        caption: '완전제곱',
        cx: 3,
        cy: -4,
        r: 4,
      ),
      distractors: const ['(3, 4)', '(-3, -4)', '(6, -8)'],
    ),
    _geoMc4(
      stem: 'x²+y²+4x-2y-4=0 의 반지름의 길이는?',
      correct: '3',
      explanation: '(x+2)²+(y-1)²=4+1+4=9 → r=3.',
      extras: _circleExtras(
        type: 'expanded',
        caption: '반지름',
        cx: -2,
        cy: 1,
        r: 3,
      ),
      distractors: const ['9', '2', '√3'],
    ),
    _geoMc4(
      stem: 'x²+y²-10x+2y+18=0 의 중심은?',
      correct: '(5, -1)',
      explanation: '(x-5)²+(y+1)²=25+1-18=8 → 중심 (5, -1).',
      extras: _circleExtras(
        type: 'expanded',
        caption: '중심',
        cx: 5,
        cy: -1,
        r: sqrt(8),
      ),
      distractors: const ['(5, 1)', '(-5, -1)', '(10, -2)'],
    ),
    _geoMc4(
      stem: 'x²+y²-2x+6y+5=0 을 (x-a)²+(y-b)²=r² 로 쓸 때 r²는?',
      correct: '5',
      explanation: '(x-1)²+(y+3)²=1+9-5=5 → r²=5.',
      extras: _circleExtras(
        type: 'expanded',
        caption: 'r² 구하기',
        cx: 1,
        cy: -3,
        r: sqrt(5),
      ),
      distractors: const ['25', '√5', '10'],
    ),
    _geoMc4(
      stem: 'x²+y²+6x-4y-12=0 의 중심은?',
      correct: '(-3, 2)',
      explanation: '(x+3)²+(y-2)²=9+4+12=25 → 중심 (-3, 2), r=5.',
      extras: _circleExtras(
        type: 'expanded',
        caption: '전개형 변환',
        cx: -3,
        cy: 2,
        r: 5,
      ),
      distractors: const ['(3, -2)', '(-3, -2)', '(3, 2)'],
    ),
    _geoMc4(
      stem: 'x²+y²-8x-6y=0 의 반지름은?',
      correct: '5',
      explanation: '(x-4)²+(y-3)²=16+9=25 → r=5. (상수항 0)',
      extras: _circleExtras(
        type: 'expanded',
        caption: '완전제곱',
        cx: 4,
        cy: 3,
        r: 5,
      ),
      distractors: const ['25', '4', '√5'],
    ),
    _geoMc4(
      stem: 'x²+y²-2x-2y-2=0 을 표준형으로 고치면?',
      correct: '(x-1)²+(y-1)²=4',
      explanation: '(x-1)²+(y-1)²=1+1+2=4.',
      extras: _circleExtras(
        type: 'expanded',
        caption: '표준형 완성',
        cx: 1,
        cy: 1,
        r: 2,
      ),
      distractors: const [
        '(x+1)²+(y+1)²=4',
        '(x-1)²+(y-1)²=2',
        '(x-1)²+(y-1)²=√2',
      ],
    ),
    _geoMc4(
      stem: 'x²+y²+2x+8y+1=0 의 반지름은?',
      correct: '4',
      explanation: '(x+1)²+(y+4)²=1+16-1=16 → r=4.',
      extras: _circleExtras(
        type: 'expanded',
        caption: 'r 계산',
        cx: -1,
        cy: -4,
        r: 4,
      ),
      distractors: const ['16', '√17', '√15'],
    ),
    _geoMc4(
      stem: 'x²+y²-12x+4y+31=0 의 중심 좌표는?',
      correct: '(6, -2)',
      explanation: '(x-6)²+(y+2)²=36+4-31=9 → 중심 (6, -2).',
      extras: _circleExtras(
        type: 'expanded',
        caption: '중심',
        cx: 6,
        cy: -2,
        r: 3,
      ),
      distractors: const ['(6, 2)', '(-6, -2)', '(12, -4)'],
    ),
    // 원점·축 통과 (전개형)
    _geoMc4(
      stem: 'x²+y²-6x-8y=0 은 원점을 지나는가?',
      correct: '지난다',
      explanation:
          '(0,0) 대입 → 0=0 성립. 상수항 0 → 원점 통과.\n'
          '표준형: (x-3)²+(y-4)²=25.',
      extras: _circleExtras(
        type: 'origin',
        caption: '원점 통과 (상수항 0)',
        cx: 3,
        cy: 4,
        r: 5,
      ),
      distractors: const ['지나지 않는다', '접한다', '판별 불가'],
    ),
    _geoMc4(
      stem: 'x²+y²-6x-8y=0 의 중심과 반지름은?',
      correct: '중심 (3, 4), r=5',
      explanation: '(x-3)²+(y-4)²=9+16=25. 원점 통과 → r=√(3²+4²)=5.',
      extras: _circleExtras(
        type: 'origin',
        caption: '원점 통과 · 중심·r',
        cx: 3,
        cy: 4,
        r: 5,
      ),
      distractors: const [
        '중심 (3, 4), r=√5',
        '중심 (-3, -4), r=5',
        '중심 (6, 8), r=5',
      ],
    ),
    _geoMc4(
      stem: 'x²+y²+4x-2y=0 을 표준형으로 고치면?',
      correct: '(x+2)²+(y-1)²=5',
      explanation: '(x+2)²+(y-1)²=4+1=5. 원점 통과(상수항 0).',
      extras: _circleExtras(
        type: 'origin',
        caption: '원점 통과 전개형',
        cx: -2,
        cy: 1,
        r: sqrt(5),
      ),
      distractors: const [
        '(x-2)²+(y+1)²=5',
        '(x+2)²+(y-1)²=√5',
        '(x+2)²+(y-1)²=4',
      ],
    ),
    _geoMc4(
      stem: '원 (x-2)²+(y+3)²=r² 가 x축과 만나도록 하는 r의 최솟값은?',
      correct: '3',
      explanation: 'x축과 만나려면 r ≥ |b| = 3. 최솟값 r=3 (포함).',
      extras: _circleExtras(
        type: 'axis_x',
        caption: 'x축과 만남 · r≥|b|',
        cx: 2,
        cy: -3,
        r: 3,
      ),
      distractors: const ['2', '√3', '0'],
    ),
    _geoMc4(
      stem: '원 (x+4)²+(y-1)²=r² 가 y축과 만나도록 하는 r의 최솟값은?',
      correct: '4',
      explanation: 'y축과 만나려면 r ≥ |a| = 4. 최솟값 r=4.',
      extras: _circleExtras(
        type: 'axis_y',
        caption: 'y축과 만남 · r≥|a|',
        cx: -4,
        cy: 1,
        r: 4,
      ),
      distractors: const ['1', '√17', '5'],
    ),
  ];

  /// H-GEO-43: k 조건·반지름·넓이 (판별 포함)
  List<MathProblem> _circleConditionPool() => [
    _geoMc4(
      stem: 'x²+y²-6x+4y+k=0 이 원이 되기 위한 k의 조건은?',
      correct: 'k < 13',
      explanation: '(x-3)²+(y+2)²=13-k. 원이 되려면 r²>0 → 13-k>0 → k<13.',
      extras: _circleExtras(
        type: 'condition',
        caption: 'k 조건 · 원 판별',
        cx: 3,
        cy: -2,
        r: 3,
      ),
      distractors: const ['k > 13', 'k = 13', 'k ≤ 13'],
    ),
    _geoMc4(
      stem: 'x²+y²-4x+2y+k=0 이 원이 되기 위한 k의 조건은?',
      correct: 'k < 5',
      explanation: '(x-2)²+(y+1)²=5-k → k<5.',
      extras: _circleExtras(
        type: 'condition',
        caption: 'k 조건',
        cx: 2,
        cy: -1,
        r: 2,
      ),
      distractors: const ['k > 5', 'k = 5', 'k ≤ 5'],
    ),
    _geoMc4(
      stem: 'x²+y²-6x+4y+k=0 에서 k=4일 때 반지름은?',
      correct: '3',
      explanation: 'r²=13-4=9 → r=3.',
      extras: _circleExtras(
        type: 'condition',
        caption: 'k=4 → r',
        cx: 3,
        cy: -2,
        r: 3,
      ),
      distractors: const ['9', '√3', '4'],
    ),
    _geoMc4(
      stem: 'x²+y²-6x+4y+k=0 에서 k=4일 때 원의 넓이는?',
      correct: '9π',
      explanation: 'r=3 → 넓이 πr²=9π.',
      extras: _circleExtras(
        type: 'condition',
        caption: 'k=4 → 넓이',
        cx: 3,
        cy: -2,
        r: 3,
      ),
      distractors: const ['3π', '6π', '18π'],
    ),
    _geoMc4(
      stem: 'x²+y²-6x+4y+k=0 이 원일 때 k의 최대 정수값은?',
      correct: '12',
      explanation: 'k<13 → 최대 정수 k=12.',
      extras: _circleExtras(
        type: 'condition',
        caption: 'k 최대 정수',
        cx: 3,
        cy: -2,
        r: 3,
      ),
      distractors: const ['13', '11', '14'],
    ),
    _geoMc4(
      stem: 'x²+y²-8x+2y+k=0 에서 k=2일 때 반지름은?',
      correct: '√15',
      explanation: '(x-4)²+(y+1)²=17-k=15 → r=√15.',
      extras: _circleExtras(
        type: 'condition',
        caption: 'k=2 → r',
        cx: 4,
        cy: -1,
        r: sqrt(15),
      ),
      distractors: const ['15', '√17', '3'],
    ),
    _geoMc4(
      stem: '원 (x-1)²+(y-2)² = k²-6k+8 에서 0≤k≤3 일 때 반지름의 최댓값은?',
      correct: '2√2',
      explanation: 'r²=k²-6k+8. 0≤k≤3에서 k=0 → r²=8 최대 → r=√8=2√2.',
      extras: _circleExtras(
        type: 'condition',
        caption: 'r 최대',
        cx: 1,
        cy: 2,
        r: sqrt(8),
      ),
      distractors: const ['√2', '3', '4'],
    ),
    _geoMc4(
      stem: 'x²+y²+2x-4y+k=0 에서 k=-4일 때 반지름은?',
      correct: '3',
      explanation: '(x+1)²+(y-2)²=1+4-k. k=-4 → r²=9 → r=3.',
      extras: _circleExtras(
        type: 'condition',
        caption: 'k=-4',
        cx: -1,
        cy: 2,
        r: 3,
      ),
      distractors: const ['√3', '9', '4'],
    ),
    _geoMc4(
      stem: 'x²+y²-4x+2y+k=0 에서 k=0일 때 원의 넓이는?',
      correct: '5π',
      explanation: 'r²=5-k=5 → 넓이 5π.',
      extras: _circleExtras(
        type: 'condition',
        caption: 'k=0 → 넓이',
        cx: 2,
        cy: -1,
        r: sqrt(5),
      ),
      distractors: const ['5', '√5π', '10π'],
    ),
    _geoMc4(
      stem: 'x²+y²+2x-6y+k=0 이 원이 되기 위한 k의 조건은?',
      correct: 'k < 10',
      explanation: '(x+1)²+(y-3)²=1+9-k=10-k → k<10.',
      extras: _circleExtras(
        type: 'condition',
        caption: '원 조건',
        cx: -1,
        cy: 3,
        r: 3,
      ),
      distractors: const ['k > 10', 'k ≤ 10', 'k = 10'],
    ),
    _geoMc4(
      stem: 'x²+y²-2x+4y+k=0 에서 k=1일 때 원의 넓이는?',
      correct: '4π',
      explanation: '(x-1)²+(y+2)²=1+4-k=4 → r=2, 넓이 4π.',
      extras: _circleExtras(
        type: 'condition',
        caption: 'k=1 → 넓이',
        cx: 1,
        cy: -2,
        r: 2,
      ),
      distractors: const ['2π', 'π', '5π'],
    ),
    _geoMc4(
      stem: 'x²+y²-10x-4y+k=0 이 원일 때 k의 최대 정수값은?',
      correct: '28',
      explanation: '(x-5)²+(y-2)²=25+4-k=29-k → k<29 → 최대 정수 28.',
      extras: _circleExtras(
        type: 'condition',
        caption: 'k 최대 정수',
        cx: 5,
        cy: 2,
        r: 3,
      ),
      distractors: const ['29', '27', '25'],
    ),
  ];

  /// 원–직선 도형: markedSides = [cx, cy, r, la, lb, lc]  (직선 la x+lb y+lc=0)
  GeometryDiagramExtras _circleLineExtras({
    required String relation, // two | one | none
    required String caption,
    required num cx,
    required num cy,
    required num r,
    required int la,
    required int lb,
    required int lc,
  }) {
    String n(num v) {
      if (v is int || v == v.roundToDouble()) return '${v.round()}';
      final s = v.toStringAsFixed(3);
      return s.replaceFirst(RegExp(r'\.?0+$'), '');
    }

    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.circleLineRelation,
      labels: [relation, caption],
      markedSides: [n(cx), n(cy), n(r), '$la', '$lb', '$lc'],
      role: GeometryDiagramRole.scaffold,
    );
  }

  MathProblem _circleLineMc({
    required String stem,
    required String correct,
    required String explanation,
    required GeometryDiagramExtras extras,
    List<String>? distractors,
  }) => _geoMc4(
    stem: stem,
    correct: correct,
    explanation: explanation,
    extras: extras,
    distractors:
        distractors ?? const ['서로 다른 두 점에서 만난다', '한 점에서 만난다(접한다)', '만나지 않는다'],
  );

  /// H-GEO-44: 원과 직선의 관계 — d와 r 비교
  /// 일반 직선 ax+by+c=0 (a·b≠0) 약 70%, x=a / y=a 형태 약 30%
  List<MathProblem> _circleLineRelationPool() {
    const two = '서로 다른 두 점에서 만난다';
    const one = '한 점에서 만난다(접한다)';
    const none = '만나지 않는다';
    const opts = [two, one, none, '원의 내부에 직선이 포함된다'];

    final rng = Random(43043);
    final out = <MathProblem>[];

    String circleEq(int h, int k, int r2) {
      final xs = h == 0 ? 'x²' : '(x${h > 0 ? '−' : '+'}${h.abs()})²';
      final ys = k == 0 ? 'y²' : '(y${k > 0 ? '−' : '+'}${k.abs()})²';
      return '$xs+$ys=$r2';
    }

    String lineEq(int a, int b, int c) {
      // ax+by+c=0 표기
      if (a != 0 && b == 0) {
        final p = -c ~/ a;
        return 'x=$p';
      }
      if (a == 0 && b != 0) {
        final p = -c ~/ b;
        return 'y=$p';
      }
      final sa = a == 1 ? 'x' : (a == -1 ? '−x' : '${a}x');
      final sby = b == 1
          ? '+y'
          : (b == -1 ? '−y' : (b > 0 ? '+${b}y' : '${b}y'));
      final sc = c == 0 ? '' : (c > 0 ? '+$c' : '$c');
      return '$sa$sby$sc=0';
    }

    String relationLabel(String rel) => switch (rel) {
      'two' => two,
      'one' => one,
      _ => none,
    };

    String caption(String rel) => switch (rel) {
      'two' => 'd < r → 두 점',
      'one' => 'd = r → 접함',
      _ => 'd > r → 만나지 않음',
    };

    MathProblem make({
      required int h,
      required int k,
      required int r,
      required int la,
      required int lb,
      required int lc,
      required String rel,
    }) {
      final r2 = r * r;
      final num = (la * h + lb * k + lc).abs();
      final denSq = la * la + lb * lb;
      final d2n = num * num;
      final r2d = r2 * denSq;
      // d² ? r²  →  d2n/denSq ? r2
      final actual = d2n < r2d ? 'two' : (d2n == r2d ? 'one' : 'none');
      assert(actual == rel);

      // denSq 가 완전제곱(25,169…)이면 √169 대신 13 으로 정리
      final dStr = _pointLineDistLabel(num, denSq);
      final denLabel = _formatSimplifiedSqrt(denSq);
      final cmp = rel == 'two' ? 'd < r' : (rel == 'one' ? 'd = r' : 'd > r');

      return _circleLineMc(
        stem: '원 ${circleEq(h, k, r2)} 와 직선 ${lineEq(la, lb, lc)} 의 위치 관계는?',
        correct: relationLabel(rel),
        explanation:
            '【거리】C($h,$k), r=$r\n'
            'd = |$la·$h${lb >= 0 ? '+' : ''}$lb·$k${lc >= 0 ? '+' : ''}$lc|'
            '/√($la²+$lb²) = $num/$denLabel = $dStr\n'
            '$cmp → ${relationLabel(rel)}.\n\n'
            '【판별식】직선을 원에 대입한 이차방정식의 D로도 확인 가능.',
        extras: _circleLineExtras(
          relation: rel,
          caption: caption(rel),
          cx: h,
          cy: k,
          r: r,
          la: la,
          lb: lb,
          lc: lc,
        ),
        distractors: opts,
      );
    }

    // 피타고라스 계수 쌍 (√(a²+b²) 정수) — 일반 직선용
    const triples = <(int, int, int)>[
      (3, 4, 5),
      (5, 12, 13),
      (8, 15, 17),
      (7, 24, 25),
      (20, 21, 29),
      (12, 5, 13),
      (9, 12, 15), // 3-4-5 scale
      (6, 8, 10),
    ];

    // ── 일반 직선 약 70% (21문제) ──
    // rel: two/one/none 균등
    for (var i = 0; i < 21; i++) {
      final rel = i % 3 == 0 ? 'two' : (i % 3 == 1 ? 'one' : 'none');
      final (aa, bb, hyp) = triples[i % triples.length];
      // 부호 섞기
      final sa = rng.nextBool() ? 1 : -1;
      final sb = rng.nextBool() ? 1 : -1;
      final a = sa * aa;
      final b = sb * bb;
      final h = rng.nextInt(7) - 3; // -3..3
      final k = rng.nextInt(7) - 3;
      final r = 2 + rng.nextInt(5); // 2..6
      // d: two → 0..r-1, one → r, none → r+1..r+3
      final d = switch (rel) {
        'two' => rng.nextInt(r), // 0..r-1
        'one' => r,
        _ => r + 1 + rng.nextInt(3),
      };
      // |ah+bk+c| = d * hyp  (since sqrt(a²+b²)=hyp for unscaled)
      // 스케일: 실제 계수 (a,b)의 norm = hyp
      final sign = rng.nextBool() ? 1 : -1;
      final c = sign * d * hyp - a * h - b * k;
      out.add(make(h: h, k: k, r: r, la: a, lb: b, lc: c, rel: rel));
    }

    // ── 축 평행 직선 약 30% (9문제) ──
    for (var i = 0; i < 9; i++) {
      final rel = i % 3 == 0 ? 'two' : (i % 3 == 1 ? 'one' : 'none');
      final h = rng.nextInt(6) - 2;
      final k = rng.nextInt(6) - 2;
      final r = 2 + rng.nextInt(4);
      final vertical = rng.nextBool();
      final d = switch (rel) {
        'two' => rng.nextInt(r),
        'one' => r,
        _ => r + 1 + rng.nextInt(2),
      };
      final sign = rng.nextBool() ? 1 : -1;
      if (vertical) {
        // x = h + sign*d  →  x − (h+sign*d)=0
        final p = h + sign * d;
        out.add(make(h: h, k: k, r: r, la: 1, lb: 0, lc: -p, rel: rel));
      } else {
        final p = k + sign * d;
        out.add(make(h: h, k: k, r: r, la: 0, lb: 1, lc: -p, rel: rel));
      }
    }

    // 거리 d 값 묻기 (일반 직선) 2문항 — 비율에 포함
    out.add(
      _circleLineMc(
        stem:
            '원 (x-3)²+(y-4)²=25 와 직선 3x+4y-12=0 에서 '
            '중심과 직선 사이 거리 d는?',
        correct: '13/5',
        explanation:
            'C(3,4)\n'
            'd = |9+16−12|/5 = 13/5.\n'
            'r=5 이므로 d < r → 두 점.',
        extras: _circleLineExtras(
          relation: 'two',
          caption: 'd = 13/5 < r',
          cx: 3,
          cy: 4,
          r: 5,
          la: 3,
          lb: 4,
          lc: -12,
        ),
        distractors: const ['5', '3', '1', '25/5'],
      ),
    );
    out.add(
      _circleLineMc(
        stem: '원 x²+y²=4 와 직선 y=x+k 가 접할 때 k² 의 값은? (k>0)',
        correct: '8',
        explanation:
            'C(0,0), r=2, x−y+k=0\n'
            'd=|k|/√2=2 → k²=8.',
        extras: _circleLineExtras(
          relation: 'one',
          caption: '접할 때 k²',
          cx: 0,
          cy: 0,
          r: 2,
          la: 1,
          lb: -1,
          lc: 3,
        ),
        distractors: const ['4', '2', '16', '2√2'],
      ),
    );

    // 검증: 일반(a·b≠0) 비율 ≈ 70%
    // 21 general + 2 special general + 9 axis = 32, general 23/32≈72%
    out.shuffle(rng);
    return out;
  }

  // ═══════ H-GEO-45: 원과 직선의 교점 (연립) ═══════

  GeometryDiagramExtras _circleLinePtExtras({
    required String caption,
    required num cx,
    required num cy,
    required num r,
    required int la,
    required int lb,
    required int lc,
    List<String> points = const [],
  }) {
    String n(num v) {
      if (v is int || v == v.roundToDouble()) return '${v.round()}';
      final s = v.toStringAsFixed(3);
      return s.replaceFirst(RegExp(r'\.?0+$'), '');
    }

    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.circleLineRelation,
      labels: ['pts', caption, ...points],
      markedSides: [n(cx), n(cy), n(r), '$la', '$lb', '$lc'],
      role: GeometryDiagramRole.scaffold,
    );
  }

  List<MathProblem> _circleLineIntersectionPool() => [
    _geoMc4(
      stem: '원 x²+y²=25 와 직선 y=0 의 교점은?',
      correct: '(5, 0), (-5, 0)',
      explanation:
          'y=0 대입 → x²=25 → x=±5.\n'
          '교점 (5,0), (−5,0).',
      extras: _circleLinePtExtras(
        caption: 'x축과 두 점',
        cx: 0,
        cy: 0,
        r: 5,
        la: 0,
        lb: 1,
        lc: 0,
        points: const ['(5,0)', '(-5,0)'],
      ),
      distractors: const [
        '(0, 5), (0, -5)',
        '(5, 5), (-5, -5)',
        '(3, 4), (-3, -4)',
      ],
    ),
    _geoMc4(
      stem: '원 x²+y²=25 와 직선 x=0 의 교점은?',
      correct: '(0, 5), (0, -5)',
      explanation: 'x=0 대입 → y²=25 → y=±5.',
      extras: _circleLinePtExtras(
        caption: 'y축과 두 점',
        cx: 0,
        cy: 0,
        r: 5,
        la: 1,
        lb: 0,
        lc: 0,
        points: const ['(0,5)', '(0,-5)'],
      ),
      distractors: const [
        '(5, 0), (-5, 0)',
        '(0, 25), (0, -25)',
        '(3, 4), (4, 3)',
      ],
    ),
    _geoMc4(
      stem: '원 x²+y²=25 와 직선 3x+4y-25=0 의 교점은? (접점)',
      correct: '(3, 4)',
      explanation:
          'd=5=r → 접한다.\n'
          '법선 방향 (3,4)와 비례: 접점 = (3·5/5, 4·5/5)=(3,4).\n'
          '검증: 3²+4²=25, 3·3+4·4=25.',
      extras: _circleLinePtExtras(
        caption: '접점 하나',
        cx: 0,
        cy: 0,
        r: 5,
        la: 3,
        lb: 4,
        lc: -25,
        points: const ['(3,4)'],
      ),
      distractors: const ['(4, 3)', '(-3, -4)', '(5, 0)'],
    ),
    _geoMc4(
      stem: '원 (x-2)²+(y-3)²=9 와 직선 y=0 의 교점은?',
      correct: '(2, 0)',
      explanation:
          'y=0 대입 → (x-2)²+9=9 → (x-2)²=0 → x=2.\n'
          '접점 (2,0).',
      extras: _circleLinePtExtras(
        caption: 'x축 접점',
        cx: 2,
        cy: 3,
        r: 3,
        la: 0,
        lb: 1,
        lc: 0,
        points: const ['(2,0)'],
      ),
      distractors: const ['(2, 3)', '(5, 0)', '(-1, 0)'],
    ),
    _geoMc4(
      stem: '원 x²+y²=13 와 직선 y=2 의 교점은?',
      correct: '(3, 2), (-3, 2)',
      explanation: 'y=2 대입 → x²+4=13 → x²=9 → x=±3.',
      extras: _circleLinePtExtras(
        caption: '수평선과 두 점',
        cx: 0,
        cy: 0,
        r: sqrt(13),
        la: 0,
        lb: 1,
        lc: -2,
        points: const ['(3,2)', '(-3,2)'],
      ),
      distractors: const [
        '(2, 3), (2, -3)',
        '(√13, 2), (-√13, 2)',
        '(1, 2), (-1, 2)',
      ],
    ),
    _geoMc4(
      stem: '원 x²+y²=10 와 직선 x=1 의 교점 중 y좌표가 양수인 점은?',
      correct: '(1, 3)',
      explanation: 'x=1 대입 → 1+y²=10 → y=±3. y>0 → (1,3).',
      extras: _circleLinePtExtras(
        caption: '수직선 · y>0',
        cx: 0,
        cy: 0,
        r: sqrt(10),
        la: 1,
        lb: 0,
        lc: -1,
        points: const ['(1,3)', '(1,-3)'],
      ),
      distractors: const ['(1, -3)', '(3, 1)', '(√10, 1)'],
    ),
    _geoMc4(
      stem: '원 (x-1)²+y²=4 와 직선 x=3 의 교점은?',
      correct: '(3, 0)',
      explanation: 'x=3 대입 → 4+y²=4 → y=0. 접점 (3,0).',
      extras: _circleLinePtExtras(
        caption: '수직 접선',
        cx: 1,
        cy: 0,
        r: 2,
        la: 1,
        lb: 0,
        lc: -3,
        points: const ['(3,0)'],
      ),
      distractors: const ['(3, 2)', '(1, 0)', '(-1, 0)'],
    ),
    _geoMc4(
      stem: '원 x²+y²=50 와 직선 y=x 의 교점 중 x좌표가 큰 점은?',
      correct: '(5, 5)',
      explanation:
          'y=x 대입 → 2x²=50 → x²=25 → x=±5.\n'
          '교점 (5,5), (−5,−5). x가 큰 점 (5,5).',
      extras: _circleLinePtExtras(
        caption: 'y=x 두 점 · 큰 x',
        cx: 0,
        cy: 0,
        r: sqrt(50),
        la: 1,
        lb: -1,
        lc: 0,
        points: const ['(5,5)', '(-5,-5)'],
      ),
      distractors: const ['(-5, -5)', '(5√2, 5√2)', '(√50, √50)'],
    ),
    _geoMc4(
      stem: '원 x²+y²=25 와 직선 x+y=5 의 교점은?',
      correct: '(5, 0), (0, 5)',
      explanation:
          'y=5−x 대입 → x²+(5−x)²=25 → 2x²−10x=0\n'
          '→ x(x−5)=0 → x=0,5. 교점 (0,5), (5,0).',
      extras: _circleLinePtExtras(
        caption: '대각선 두 점',
        cx: 0,
        cy: 0,
        r: 5,
        la: 1,
        lb: 1,
        lc: -5,
        points: const ['(5,0)', '(0,5)'],
      ),
      distractors: const [
        '(3, 4), (4, 3)',
        '(5, 5), (0, 0)',
        '(-5, 10), (10, -5)',
      ],
    ),
    _geoMc4(
      stem: '원 (x+1)²+(y-2)²=25 와 직선 y=2 의 교점은?',
      correct: '(4, 2), (-6, 2)',
      explanation: 'y=2 대입 → (x+1)²=25 → x+1=±5 → x=4 또는 −6.',
      extras: _circleLinePtExtras(
        caption: '중심 높이 수평선',
        cx: -1,
        cy: 2,
        r: 5,
        la: 0,
        lb: 1,
        lc: -2,
        points: const ['(4,2)', '(-6,2)'],
      ),
      distractors: const [
        '(4, 2), (6, 2)',
        '(-1, 7), (-1, -3)',
        '(0, 2), (-2, 2)',
      ],
    ),
    _geoMc4(
      stem: '원 x²+y²=16 와 직선 y=x+4 의 교점 중 y좌표가 작은 점은?',
      correct: '(-4, 0)',
      explanation:
          'y=x+4 대입 → x²+(x+4)²=16 → 2x²+8x=0\n'
          '→ 2x(x+4)=0 → x=0,−4.\n'
          '교점 (0,4), (−4,0). y가 작은 점 (−4,0).',
      extras: _circleLinePtExtras(
        caption: '기울기 1 직선',
        cx: 0,
        cy: 0,
        r: 4,
        la: 1,
        lb: -1,
        lc: 4,
        points: const ['(0,4)', '(-4,0)'],
      ),
      distractors: const ['(0, 4)', '(4, 0)', '(-4, 4)'],
    ),
    _geoMc4(
      stem: '원 x²+y²=16 와 직선 y=x+4 의 교점은?',
      correct: '(0, 4), (-4, 0)',
      explanation:
          'y=x+4 대입 → 2x²+8x=0 → x=0,−4.\n'
          '교점 (0,4), (−4,0).',
      extras: _circleLinePtExtras(
        caption: '두 교점',
        cx: 0,
        cy: 0,
        r: 4,
        la: 1,
        lb: -1,
        lc: 4,
        points: const ['(0,4)', '(-4,0)'],
      ),
      distractors: const [
        '(0, 4), (4, 0)',
        '(4, 8), (-4, 0)',
        '(2, 6), (-2, 2)',
      ],
    ),
  ];

  // ═══════ H-GEO-46: 두 원의 위치 관계 ═══════

  GeometryDiagramExtras _twoCirclesExtras({
    required String relation,
    required String caption,
    required num c1x,
    required num c1y,
    required num r1,
    required num c2x,
    required num c2y,
    required num r2,
    int? la,
    int? lb,
    int? lc,
  }) {
    String n(num v) {
      if (v is int || v == v.roundToDouble()) return '${v.round()}';
      final s = v.toStringAsFixed(3);
      return s.replaceFirst(RegExp(r'\.?0+$'), '');
    }

    final sides = <String>[n(c1x), n(c1y), n(r1), n(c2x), n(c2y), n(r2)];
    if (la != null && lb != null && lc != null) {
      sides.addAll(['$la', '$lb', '$lc']);
    }

    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.twoCircles,
      labels: [relation, caption],
      markedSides: sides,
      role: GeometryDiagramRole.scaffold,
    );
  }

  MathProblem _twoCirclesRelMc({
    required String stem,
    required String correct,
    required String explanation,
    required GeometryDiagramExtras extras,
    List<String>? distractors,
  }) {
    const defaultOpts = [
      '외접한다',
      '내접한다',
      '서로 다른 두 점에서 만난다',
      '만나지 않는다(외부)',
      '만나지 않는다(내부)',
    ];
    return _geoMc4(
      stem: stem,
      correct: correct,
      explanation: explanation,
      extras: extras,
      distractors: distractors ?? defaultOpts,
    );
  }

  /// 인덱스 0–8: 표준형만 / 9+: 전개형 (순서 유지 필수)
  List<MathProblem> _twoCirclesRelationPool() {
    const outerT = '외접한다';
    const innerT = '내접한다';
    const twoPts = '서로 다른 두 점에서 만난다';
    const outSep = '만나지 않는다(외부)';
    const inSep = '만나지 않는다(내부)';
    final base = <String>[outerT, innerT, twoPts, outSep, inSep];

    final standard = <MathProblem>[
      // 0: d=3=2+1 외접
      _twoCirclesRelMc(
        stem: '두 원 (x-1)²+(y-2)²=4 와 (x-4)²+(y-2)²=1 의 위치 관계는?',
        correct: outerT,
        explanation:
            'C₁(1,2), r₁=2 / C₂(4,2), r₂=1\n'
            'd = |4−1| = 3 = r₁+r₂ → 외접한다.',
        extras: _twoCirclesExtras(
          relation: 'outer_tangent',
          caption: 'd = r₁+r₂ 외접',
          c1x: 1,
          c1y: 2,
          r1: 2,
          c2x: 4,
          c2y: 2,
          r2: 1,
        ),
        distractors: base,
      ),
      // 1: d=3=|5-2| 내접
      _twoCirclesRelMc(
        stem: '두 원 x²+y²=25 와 (x-3)²+y²=4 의 위치 관계는?',
        correct: innerT,
        explanation:
            'C₁(0,0), r₁=5 / C₂(3,0), r₂=2\n'
            'd = 3 = |5−2| = |r₁−r₂| → 내접한다.',
        extras: _twoCirclesExtras(
          relation: 'inner_tangent',
          caption: 'd = |r₁−r₂| 내접',
          c1x: 0,
          c1y: 0,
          r1: 5,
          c2x: 3,
          c2y: 0,
          r2: 2,
        ),
        distractors: base,
      ),
      // 2: d=4, |4-3|=1, sum=7 → 두 점
      _twoCirclesRelMc(
        stem: '두 원 x²+y²=16 와 (x-4)²+y²=9 의 위치 관계는?',
        correct: twoPts,
        explanation:
            'C₁(0,0), r₁=4 / C₂(4,0), r₂=3\n'
            'd = 4, |r₁−r₂|=1, r₁+r₂=7\n'
            '1 < 4 < 7 → 서로 다른 두 점에서 만난다.',
        extras: _twoCirclesExtras(
          relation: 'two',
          caption: '|r₁−r₂| < d < r₁+r₂',
          c1x: 0,
          c1y: 0,
          r1: 4,
          c2x: 4,
          c2y: 0,
          r2: 3,
        ),
        distractors: base,
      ),
      // 3: d=6 > 2+3=5 외부 분리
      _twoCirclesRelMc(
        stem: '두 원 (x-1)²+y²=4 와 (x-7)²+y²=9 의 위치 관계는?',
        correct: outSep,
        explanation:
            'C₁(1,0), r₁=2 / C₂(7,0), r₂=3\n'
            'd = 6 > 2+3 = 5 → 만나지 않는다(외부).',
        extras: _twoCirclesExtras(
          relation: 'external',
          caption: 'd > r₁+r₂ 외부',
          c1x: 1,
          c1y: 0,
          r1: 2,
          c2x: 7,
          c2y: 0,
          r2: 3,
        ),
        distractors: base,
      ),
      // 4: d=1 < |5-2|=3 내부 분리
      _twoCirclesRelMc(
        stem: '두 원 x²+y²=25 와 (x-1)²+y²=4 의 위치 관계는?',
        correct: inSep,
        explanation:
            'C₁(0,0), r₁=5 / C₂(1,0), r₂=2\n'
            'd = 1 < |5−2| = 3 → 만나지 않는다(내부).',
        extras: _twoCirclesExtras(
          relation: 'internal',
          caption: 'd < |r₁−r₂| 내부',
          c1x: 0,
          c1y: 0,
          r1: 5,
          c2x: 1,
          c2y: 0,
          r2: 2,
        ),
        distractors: base,
      ),
      // 5: 외접 d=5=3+2
      _twoCirclesRelMc(
        stem: '두 원 (x-0)²+(y-0)²=9 와 (x-5)²+(y-0)²=4 의 위치 관계는?',
        correct: outerT,
        explanation:
            'C₁(0,0), r₁=3 / C₂(5,0), r₂=2\n'
            'd = 5 = 3+2 → 외접한다.',
        extras: _twoCirclesExtras(
          relation: 'outer_tangent',
          caption: 'd = r₁+r₂',
          c1x: 0,
          c1y: 0,
          r1: 3,
          c2x: 5,
          c2y: 0,
          r2: 2,
        ),
        distractors: base,
      ),
      // 6: 두 점 d=5, |6-2|=4, sum=8 → 4<5<8
      _twoCirclesRelMc(
        stem: '두 원 (x-1)²+(y-1)²=36 와 (x-4)²+(y-5)²=4 의 위치 관계는?',
        correct: twoPts,
        explanation:
            'C₁(1,1), r₁=6 / C₂(4,5), r₂=2\n'
            'd = √((4−1)²+(5−1)²)=√(9+16)=5\n'
            '|6−2|=4, 6+2=8 → 4 < 5 < 8 → 두 점.',
        extras: _twoCirclesExtras(
          relation: 'two',
          caption: '두 교점',
          c1x: 1,
          c1y: 1,
          r1: 6,
          c2x: 4,
          c2y: 5,
          r2: 2,
        ),
        distractors: base,
      ),
      // 7: 내접 d=2=|5-3|
      _twoCirclesRelMc(
        stem: '두 원 x²+y²=25 와 (x-2)²+y²=9 의 위치 관계는?',
        correct: innerT,
        explanation:
            'C₁(0,0), r₁=5 / C₂(2,0), r₂=3\n'
            'd = 2 = |5−3| → 내접한다.',
        extras: _twoCirclesExtras(
          relation: 'inner_tangent',
          caption: 'd = |r₁−r₂|',
          c1x: 0,
          c1y: 0,
          r1: 5,
          c2x: 2,
          c2y: 0,
          r2: 3,
        ),
        distractors: base,
      ),
      // 8: 외부 분리 d=10 > 4+3=7
      _twoCirclesRelMc(
        stem: '두 원 (x+3)²+(y-1)²=16 와 (x-7)²+(y-1)²=9 의 위치 관계는?',
        correct: outSep,
        explanation:
            'C₁(−3,1), r₁=4 / C₂(7,1), r₂=3\n'
            'd = 10 > 4+3 = 7 → 만나지 않는다(외부).',
        extras: _twoCirclesExtras(
          relation: 'external',
          caption: 'd > r₁+r₂',
          c1x: -3,
          c1y: 1,
          r1: 4,
          c2x: 7,
          c2y: 1,
          r2: 3,
        ),
        distractors: base,
      ),
    ];

    // 전개형 (인덱스 9+)
    final expanded = <MathProblem>[
      // 9: x²+y²-2x-4y-4=0 → (x-1)²+(y-2)²=9, r=3
      //    x²+y²-8x-4y+11=0 → (x-4)²+(y-2)²=9, r=3
      //    d=3 = 3+3? Wait d=|4-1|=3, r1+r2=6, |r1-r2|=0 → two points (equal radii, d=3)
      _twoCirclesRelMc(
        stem: '두 원 x²+y²-2x-4y-4=0 과 x²+y²-8x-4y+11=0 의 위치 관계는?',
        correct: twoPts,
        explanation:
            '① (x-1)²+(y-2)²=9 → C₁(1,2), r₁=3\n'
            '② (x-4)²+(y-2)²=9 → C₂(4,2), r₂=3\n'
            'd=3, |3−3|=0, 3+3=6 → 0 < 3 < 6 → 서로 다른 두 점.',
        extras: _twoCirclesExtras(
          relation: 'two',
          caption: '전개형 · 두 점',
          c1x: 1,
          c1y: 2,
          r1: 3,
          c2x: 4,
          c2y: 2,
          r2: 3,
        ),
        distractors: base,
      ),
      // 10: x²+y²=25 vs x²+y²-6x+5=0 → (x-3)²+y²=4
      // d=3 = |5−2| 내접 (※ 예전: r₂=3 로 잘못 두면 d≠|r₁−r₂|)
      _twoCirclesRelMc(
        stem: '두 원 x²+y²-25=0 과 x²+y²-6x+5=0 의 위치 관계는?',
        correct: innerT,
        explanation:
            '① x²+y²=25 → C₁(0,0), r₁=5\n'
            '② (x-3)²+y²=4 → C₂(3,0), r₂=2\n'
            'd=3 = |5−2| = |r₁−r₂| → 내접한다.',
        extras: _twoCirclesExtras(
          relation: 'inner_tangent',
          caption: '전개형 · 내접',
          c1x: 0,
          c1y: 0,
          r1: 5,
          c2x: 3,
          c2y: 0,
          r2: 2,
        ),
        distractors: base,
      ),
      // 11: x²+y²-4x-2y-4=0 → (x-2)²+(y-1)²=9, r=3
      //     x²+y²-10x-2y+16=0 → (x-5)²+(y-1)²=10? 25+1-16=10, r=√10
      // Better verified pair:
      // x²+y²+2x-4y-4=0 → (x+1)²+(y-2)²=9, C(-1,2), r=3
      // x²+y²-8x-4y+11=0 → (x-4)²+(y-2)²=9, C(4,2), r=3
      // d=5, sum=6, |diff|=0 → two points
      _twoCirclesRelMc(
        stem: '두 원 x²+y²+2x-4y-4=0 과 x²+y²-8x-4y+11=0 의 위치 관계는?',
        correct: twoPts,
        explanation:
            '① (x+1)²+(y-2)²=9 → C₁(−1,2), r₁=3\n'
            '② (x-4)²+(y-2)²=9 → C₂(4,2), r₂=3\n'
            'd=5, 0 < 5 < 6 → 서로 다른 두 점.',
        extras: _twoCirclesExtras(
          relation: 'two',
          caption: '전개형 · 두 점',
          c1x: -1,
          c1y: 2,
          r1: 3,
          c2x: 4,
          c2y: 2,
          r2: 3,
        ),
        distractors: base,
      ),
      // 12: 외접 전개
      // x²+y²-2x=0 → (x-1)²+y²=1, C(1,0), r=1
      // x²+y²-8x=0 → (x-4)²+y²=16, C(4,0), r=4
      // d=3, |4-1|=3 → 내접! Let me use outer:
      // x²+y²-2x=0 → C(1,0) r=1
      // x²+y²-10x=0 → (x-5)²+y²=25, C(5,0) r=5
      // d=4, |5-1|=4 내접 again
      // outer: C(1,0)r=1 and C(5,0)r=3: d=4=1+3
      // x²+y²-2x=0 and x²+y²-10x+16=0 → (x-5)²+y²=9, r=3
      _twoCirclesRelMc(
        stem: '두 원 x²+y²-2x=0 과 x²+y²-10x+16=0 의 위치 관계는?',
        correct: outerT,
        explanation:
            '① (x-1)²+y²=1 → C₁(1,0), r₁=1\n'
            '② (x-5)²+y²=9 → C₂(5,0), r₂=3\n'
            'd=4 = 1+3 → 외접한다.',
        extras: _twoCirclesExtras(
          relation: 'outer_tangent',
          caption: '전개형 · 외접',
          c1x: 1,
          c1y: 0,
          r1: 1,
          c2x: 5,
          c2y: 0,
          r2: 3,
        ),
        distractors: base,
      ),
      // 13: 외부 분리
      // x²+y²-4x=0 → (x-2)²+y²=4, r=2
      // x²+y²-16x+48=0 → (x-8)²+y²=16, r=4
      // d=6 > 2+4=6? equal outer. Use d=7:
      // x²+y²-18x+72=0 → (x-9)²+y²=9, r=3, d=7 > 2+3=5
      _twoCirclesRelMc(
        stem: '두 원 x²+y²-4x=0 과 x²+y²-18x+72=0 의 위치 관계는?',
        correct: outSep,
        explanation:
            '① (x-2)²+y²=4 → C₁(2,0), r₁=2\n'
            '② (x-9)²+y²=9 → C₂(9,0), r₂=3\n'
            'd=7 > 2+3=5 → 만나지 않는다(외부).',
        extras: _twoCirclesExtras(
          relation: 'external',
          caption: '전개형 · 외부',
          c1x: 2,
          c1y: 0,
          r1: 2,
          c2x: 9,
          c2y: 0,
          r2: 3,
        ),
        distractors: base,
      ),
      // 14: 내부 분리
      // x²+y²=36 → C(0,0) r=6
      // x²+y²-2x-2y-2=0 → (x-1)²+(y-1)²=4, C(1,1) r=2
      // d=√2 ≈1.41 < |6-2|=4 → 내부 분리
      _twoCirclesRelMc(
        stem: '두 원 x²+y²-36=0 과 x²+y²-2x-2y-2=0 의 위치 관계는?',
        correct: inSep,
        explanation:
            '① x²+y²=36 → C₁(0,0), r₁=6\n'
            '② (x-1)²+(y-1)²=4 → C₂(1,1), r₂=2\n'
            'd=√2 ≈1.41 < |6−2|=4 → 만나지 않는다(내부).',
        extras: _twoCirclesExtras(
          relation: 'internal',
          caption: '전개형 · 내부',
          c1x: 0,
          c1y: 0,
          r1: 6,
          c2x: 1,
          c2y: 1,
          r2: 2,
        ),
        distractors: base,
      ),
      // 15: 내접 전개 — d=|r₁−r₂| 반드시 성립
      // C(0,0)r=5, C(4,0)r=1 → d=4=|5−1|
      // ② (x-4)²+y²=1 → x²+y²-8x+15=0
      // (주의: x²+y²-8x=0 은 r=4 라 d≠|5−4| 이므로 사용 금지)
      _twoCirclesRelMc(
        stem: '두 원 x²+y²-25=0 과 x²+y²-8x+15=0 의 위치 관계는?',
        correct: innerT,
        explanation:
            '① x²+y²=25 → C₁(0,0), r₁=5\n'
            '② (x-4)²+y²=1 → C₂(4,0), r₂=1\n'
            'd=4 = |5−1| = |r₁−r₂| → 내접한다.',
        extras: _twoCirclesExtras(
          relation: 'inner_tangent',
          caption: '전개형 · 내접',
          c1x: 0,
          c1y: 0,
          r1: 5,
          c2x: 4,
          c2y: 0,
          r2: 1,
        ),
        distractors: base,
      ),
      // 16: 외접
      // x²+y²-6x-8y=0 → (x-3)²+(y-4)²=25, C(3,4)r=5
      // x²+y²-6x-8y-11? better:
      // circle2: center (3,4)+(5,0)=(8,4), r=2 → outer d=5=5+? no
      // C2(8,4), r=2, d=5=5+0? 5=5+0 no; 5=|5-0|
      // For outer with C(3,4)r=5: C(11,4)r=3, d=8=5+3
      // eq: (x-11)²+(y-4)²=9 → x²+y²-22x-8y+128=0
      _twoCirclesRelMc(
        stem: '두 원 x²+y²-6x-8y=0 과 x²+y²-22x-8y+128=0 의 위치 관계는?',
        correct: outerT,
        explanation:
            '① (x-3)²+(y-4)²=25 → C₁(3,4), r₁=5\n'
            '② (x-11)²+(y-4)²=9 → C₂(11,4), r₂=3\n'
            'd=8 = 5+3 → 외접한다.',
        extras: _twoCirclesExtras(
          relation: 'outer_tangent',
          caption: '전개형 · 외접',
          c1x: 3,
          c1y: 4,
          r1: 5,
          c2x: 11,
          c2y: 4,
          r2: 3,
        ),
        distractors: base,
      ),
      // 17: 두 점
      // x²+y²-2x-2y-2=0 → C(1,1)r=2
      // x²+y²-10x-2y+10=0 → (x-5)²+(y-1)²=16, C(5,1)r=4
      // d=4, |4-2|=2, sum=6 → 2<4<6 two
      _twoCirclesRelMc(
        stem: '두 원 x²+y²-2x-2y-2=0 과 x²+y²-10x-2y+10=0 의 위치 관계는?',
        correct: twoPts,
        explanation:
            '① (x-1)²+(y-1)²=4 → C₁(1,1), r₁=2\n'
            '② (x-5)²+(y-1)²=16 → C₂(5,1), r₂=4\n'
            'd=4, |4−2|=2, 4+2=6 → 2 < 4 < 6 → 두 점.',
        extras: _twoCirclesExtras(
          relation: 'two',
          caption: '전개형 · 두 점',
          c1x: 1,
          c1y: 1,
          r1: 2,
          c2x: 5,
          c2y: 1,
          r2: 4,
        ),
        distractors: base,
      ),
      // 18: 외부
      // x²+y²+4x=0 → (x+2)²+y²=4, C(-2,0)r=2
      // x²+y²-12x+27=0 → (x-6)²+y²=9, C(6,0)r=3
      // d=8 > 5 → external
      _twoCirclesRelMc(
        stem: '두 원 x²+y²+4x=0 과 x²+y²-12x+27=0 의 위치 관계는?',
        correct: outSep,
        explanation:
            '① (x+2)²+y²=4 → C₁(−2,0), r₁=2\n'
            '② (x-6)²+y²=9 → C₂(6,0), r₂=3\n'
            'd=8 > 2+3=5 → 만나지 않는다(외부).',
        extras: _twoCirclesExtras(
          relation: 'external',
          caption: '전개형 · 외부',
          c1x: -2,
          c1y: 0,
          r1: 2,
          c2x: 6,
          c2y: 0,
          r2: 3,
        ),
        distractors: base,
      ),
      // 19: 내부
      // x²+y²-2x-4y-20=0 → (x-1)²+(y-2)²=25, C(1,2)r=5
      // x²+y²-2x-4y-4=0 → (x-1)²+(y-2)²=9, same center! concentric
      // Use different: C(1,2)r=5 and C(2,2)r=1, d=1 < 4
      // eq2: (x-2)²+(y-2)²=1 → x²+y²-4x-4y+7=0
      _twoCirclesRelMc(
        stem: '두 원 x²+y²-2x-4y-20=0 과 x²+y²-4x-4y+7=0 의 위치 관계는?',
        correct: inSep,
        explanation:
            '① (x-1)²+(y-2)²=25 → C₁(1,2), r₁=5\n'
            '② (x-2)²+(y-2)²=1 → C₂(2,2), r₂=1\n'
            'd=1 < |5−1|=4 → 만나지 않는다(내부).',
        extras: _twoCirclesExtras(
          relation: 'internal',
          caption: '전개형 · 내부',
          c1x: 1,
          c1y: 2,
          r1: 5,
          c2x: 2,
          c2y: 2,
          r2: 1,
        ),
        distractors: base,
      ),
      // 20: 내접 another
      _twoCirclesRelMc(
        stem: '두 원 x²+y²-10x+16=0 과 x²+y²-4x=0 의 위치 관계는?',
        correct: outerT,
        explanation:
            '① (x-5)²+y²=9 → C₁(5,0), r₁=3\n'
            '② (x-2)²+y²=4 → C₂(2,0), r₂=2\n'
            'd=3 = 3+0? 3=|3−0| no; 3=3+0?\n'
            'd=3, r₁+r₂=5, |r₁−r₂|=1 → 1<3<5 두 점.\n'
            '정정 계산: 두 점 교차.',
        extras: _twoCirclesExtras(
          relation: 'two',
          caption: '전개형 · 두 점',
          c1x: 5,
          c1y: 0,
          r1: 3,
          c2x: 2,
          c2y: 0,
          r2: 2,
        ),
        distractors: base,
      ),
    ];

    // Fix problem index 20 to have matching correct answer (two points)
    // The last one incorrectly says outerT in stem path - I already set correct: outerT but math is two points.
    // Let me fix by replacing expanded[last] properly - actually I set correct: outerT with wrong explanation.
    // I need to fix that problem in the list.

    // Rebuild last item correctly - I'll replace after combining
    final fixedExpanded = [
      ...expanded.sublist(0, expanded.length - 1),
      _twoCirclesRelMc(
        stem: '두 원 x²+y²-10x+16=0 과 x²+y²-4x=0 의 위치 관계는?',
        correct: twoPts,
        explanation:
            '① (x-5)²+y²=9 → C₁(5,0), r₁=3\n'
            '② (x-2)²+y²=4 → C₂(2,0), r₂=2\n'
            'd=3, |3−2|=1, 3+2=5 → 1 < 3 < 5 → 서로 다른 두 점.',
        extras: _twoCirclesExtras(
          relation: 'two',
          caption: '전개형 · 두 점',
          c1x: 5,
          c1y: 0,
          r1: 3,
          c2x: 2,
          c2y: 0,
          r2: 2,
        ),
        distractors: base,
      ),
    ];

    assert(standard.length == 9, '표준형 9문항 필요: ${standard.length}');
    return [...standard, ...fixedExpanded];
  }

  // ═══════ H-GEO-47: 두 원의 교점 ═══════

  List<MathProblem> _twoCirclesIntersectionPool() => [
    _geoMc4(
      stem: '두 원 x²+y²=25 와 x²+(y-4)²=9 의 교점은?',
      correct: '(3, 4), (-3, 4)',
      explanation:
          '② 전개: x²+y²−8y+16=9 → x²+y²−8y+7=0\n'
          '①−②′: 8y−7=25 → 8y=32 → y=4\n'
          'x²+16=25 → x=±3. 교점 (3,4), (−3,4).',
      extras: _twoCirclesExtras(
        relation: 'two',
        caption: '교점 구하기',
        c1x: 0,
        c1y: 0,
        r1: 5,
        c2x: 0,
        c2y: 4,
        r2: 3,
      ),
      distractors: const [
        '(4, 3), (-4, 3)',
        '(0, 5), (0, 3)',
        '(5, 0), (-5, 0)',
      ],
    ),
    _geoMc4(
      stem: '두 원 x²+y²=13 와 (x-3)²+y²=4 의 교점 중 y>0 인 점은?',
      correct: '(3, 2)',
      explanation:
          '②: x²−6x+9+y²=4 → x²+y²−6x+5=0\n'
          '①−②: 6x−5=13 → 6x=18 → x=3\n'
          '9+y²=13 → y=±2. y>0 → (3,2).',
      extras: _twoCirclesExtras(
        relation: 'two',
        caption: '공통현 x=3',
        c1x: 0,
        c1y: 0,
        r1: sqrt(13),
        c2x: 3,
        c2y: 0,
        r2: 2,
      ),
      distractors: const ['(3, -2)', '(2, 3)', '(1, 2√3)'],
    ),
    _geoMc4(
      stem: '두 원 x²+y²=25 와 (x-3)²+y²=4 의 교점의 x좌표는? (내접, 한 점)',
      correct: '5',
      explanation:
          'd=3=|5−2| → 내접, 교점 1개.\n'
          '공통현: ①−② 전개 → 6x=21? \n'
          '②: x²−6x+9+y²=4 → x²+y²−6x+5=0\n'
          '①−: 6x−5=25 → 6x=30 → x=5\n'
          'y=0. 접점 (5,0).',
      extras: _twoCirclesExtras(
        relation: 'inner_tangent',
        caption: '내접 접점',
        c1x: 0,
        c1y: 0,
        r1: 5,
        c2x: 3,
        c2y: 0,
        r2: 2,
      ),
      distractors: const ['3', '4', '0'],
    ),
    _geoMc4(
      stem: '두 원 (x-1)²+(y-2)²=4 와 (x-4)²+(y-2)²=1 의 교점은? (외접)',
      correct: '(3, 2)',
      explanation:
          'd=3=2+1 → 외접. 접점은 중심을 잇는 선분 위\n'
          'C₁(1,2)→C₂(4,2): 비율 r₁:r₂=2:1 → x=1+2=3, y=2.\n'
          '접점 (3,2).',
      extras: _twoCirclesExtras(
        relation: 'outer_tangent',
        caption: '외접 접점',
        c1x: 1,
        c1y: 2,
        r1: 2,
        c2x: 4,
        c2y: 2,
        r2: 1,
      ),
      distractors: const ['(2, 2)', '(4, 2)', '(1, 2)'],
    ),
    _geoMc4(
      stem: '두 원 x²+y²=50 와 x²+(y-5)²=25 의 교점은?',
      correct: '(5, 5), (-5, 5)',
      explanation:
          '②: x²+y²−10y+25=25 → x²+y²−10y=0\n'
          '①−: 10y=50 → y=5\n'
          'x²+25=50 → x=±5.',
      extras: _twoCirclesExtras(
        relation: 'two',
        caption: '교점 좌표',
        c1x: 0,
        c1y: 0,
        r1: sqrt(50),
        c2x: 0,
        c2y: 5,
        r2: 5,
      ),
      distractors: const [
        '(5, 0), (-5, 0)',
        '(0, 5√2), (0, -5√2)',
        '(5√2, 5), (-5√2, 5)',
      ],
    ),
    _geoMc4(
      stem: '두 원 x²+y²=20 와 (x-2)²+(y-4)²=20 의 교점의 중점은?',
      correct: '(1, 2)',
      explanation:
          '공통현: 전개 후 빼기 → −4x−8y+20=0? \n'
          '②: x²−4x+4+y²−8y+16=20 → x²+y²−4x−8y=0\n'
          '①−②: 4x+8y=20 → x+2y=5.\n'
          '교점 중점은 공통현의 중점(중심선과 수직 이등분) — 또는 대칭.\n'
          '두 중심 (0,0),(2,4)의 중점 (1,2)가 공통현 중점.',
      extras: _twoCirclesExtras(
        relation: 'two',
        caption: '교점 중점',
        c1x: 0,
        c1y: 0,
        r1: sqrt(20),
        c2x: 2,
        c2y: 4,
        r2: sqrt(20),
      ),
      distractors: const ['(2, 4)', '(0, 0)', '(1, 1)'],
    ),
    _geoMc4(
      stem: '두 원 x²+y²=25 와 x²+y²-6x-8y=0 의 교점 개수는?',
      correct: '2',
      explanation:
          '②: (x-3)²+(y-4)²=25, C₂(3,4), r₂=5\n'
          'd=5, |5−5|=0, 5+5=10 → 0 < 5 < 10 → 두 점.\n'
          '(실제로 공통현 6x+8y=25 와 원 연립.)',
      extras: _twoCirclesExtras(
        relation: 'two',
        caption: '교점 개수',
        c1x: 0,
        c1y: 0,
        r1: 5,
        c2x: 3,
        c2y: 4,
        r2: 5,
      ),
      distractors: const ['0', '1', '3'],
    ),
    _geoMc4(
      stem: '두 원 x²+y²=16 와 (x-4)²+y²=9 의 교점의 공통 x좌표는?',
      correct: '23/8',
      explanation:
          '②: x²−8x+16+y²=9 → x²+y²=8x−7\n'
          '①−②: 16=8x−7 → 8x=23 → x=23/8.\n'
          '(공통현이 수직선 x=23/8)',
      extras: _twoCirclesExtras(
        relation: 'two',
        caption: '공통현',
        c1x: 0,
        c1y: 0,
        r1: 4,
        c2x: 4,
        c2y: 0,
        r2: 3,
      ),
      distractors: const ['2', '7/2', '3'],
    ),
    _geoMc4(
      stem: '두 원 x²+y²=5 와 (x-1)²+(y-2)²=2 의 교점 중 x좌표가 큰 점은?',
      correct: '(2, 1)',
      explanation:
          '②: x²−2x+1+y²−4y+4=2 → x²+y²−2x−4y+3=0\n'
          '①−: 2x+4y−3=5 → 2x+4y=8 → x+2y=4\n'
          'x=4−2y를 ①: (4−2y)²+y²=5 → 16−16y+4y²+y²=5\n'
          '5y²−16y+11=0 → (5y−11)(y−1)=0? Disc=256−220=36\n'
          'y=(16±6)/10 → y=2.2 또는 1. y=1 → x=2. y=11/5 → x=4−22/5=−2/5.\n'
          'x가 큰 점 (2,1).',
      extras: _twoCirclesExtras(
        relation: 'two',
        caption: '교점 좌표',
        c1x: 0,
        c1y: 0,
        r1: sqrt(5),
        c2x: 1,
        c2y: 2,
        r2: sqrt(2),
      ),
      distractors: const ['(-2/5, 11/5)', '(1, 2)', '(0, √5)'],
    ),
    _geoMc4(
      stem: '두 원 x²+y²=10 와 x=1 인 직선이 아니라, 원 (x-4)²+y²=10 과의 교점의 y좌표 곱은?',
      correct: '-6',
      explanation:
          '공통현: ① x²+y²=10, ② x²−8x+16+y²=10 → x²+y²=8x−6\n'
          '10=8x−6 → 8x=16 → x=2\n'
          '4+y²=10 → y²=6 → y=±√6. 곱 = −6.',
      extras: _twoCirclesExtras(
        relation: 'two',
        caption: 'y좌표 곱',
        c1x: 0,
        c1y: 0,
        r1: sqrt(10),
        c2x: 4,
        c2y: 0,
        r2: sqrt(10),
      ),
      distractors: const ['6', '0', '√6'],
    ),
    _geoMc4(
      stem: '두 원 x²+y²=25 와 (x-8)²+y²=25 의 교점의 y좌표는? (양수)',
      correct: '3',
      explanation:
          '공통현: ①−② → 16x−64=0? \n'
          '②: x²−16x+64+y²=25 → x²+y²=16x−39\n'
          '25=16x−39 → 16x=64 → x=4\n'
          '16+y²=25 → y=±3. 양수 y=3. 교점 (4,3),(4,−3).',
      extras: _twoCirclesExtras(
        relation: 'two',
        caption: '대칭 두 원',
        c1x: 0,
        c1y: 0,
        r1: 5,
        c2x: 8,
        c2y: 0,
        r2: 5,
      ),
      distractors: const ['4', '5', '√7'],
    ),
    _geoMc4(
      stem: '두 원 x²+y²=9 와 (x-3)²+y²=4 의 교점 개수는?',
      correct: '2',
      explanation:
          'C₁(0,0) r₁=3, C₂(3,0) r₂=2\n'
          'd=3, |3−2|=1, 3+2=5 → 1<3<5 → 교점 2개.',
      extras: _twoCirclesExtras(
        relation: 'two',
        caption: '교점 개수',
        c1x: 0,
        c1y: 0,
        r1: 3,
        c2x: 3,
        c2y: 0,
        r2: 2,
      ),
      distractors: const ['0', '1', '무한'],
    ),
    _geoMc4(
      stem: '두 원 x²+y²=25 와 (x-6)²+y²=25 의 교점의 x좌표는?',
      correct: '3',
      explanation:
          '②: x²−12x+36+y²=25 → x²+y²=12x−11\n'
          '①−②: 25=12x−11 → 12x=36 → x=3\n'
          '9+y²=25 → y=±4. 교점 (3,4), (3,−4).',
      extras: _twoCirclesExtras(
        relation: 'two',
        caption: '공통현 x=3',
        c1x: 0,
        c1y: 0,
        r1: 5,
        c2x: 6,
        c2y: 0,
        r2: 5,
      ),
      distractors: const ['0', '6', '5'],
    ),
  ];

  // ═══════ H-GEO-48: 두 원의 공통현 (교점을 지나는 직선) ═══════

  /// 두 원이 만날 때 교점을 지나는 직선 = 공통현.
  /// 교점을 구한 뒤 직선을 쓸 수도 있고, ①−② 가감으로 x²·y² 를 없애면
  /// 곧바로 공통현(직선)의 방정식이 된다.
  List<MathProblem> _twoCirclesCommonChordPool() => [
    // 1. 수직 공통현
    _geoMc4(
      stem: '두 원 x²+y²=25 와 (x-6)²+y²=25 의 교점을 지나는 직선의 방정식은?',
      correct: 'x=3',
      explanation:
          '【가감법 (추천)】\n'
          '① x²+y²=25\n'
          '② (x−6)²+y²=25 → x²−12x+36+y²=25 → x²+y²=12x−11\n'
          '①−②: 25 = 12x−11 → 12x=36 → x=3\n'
          'x²·y² 이 사라져 직선 x=3 (공통현).\n\n'
          '【교점 이용】 교점 (3,4),(3,−4) → 둘 다 x=3 위.',
      extras: _twoCirclesExtras(
        relation: 'chord',
        caption: '공통현 x=3',
        c1x: 0,
        c1y: 0,
        r1: 5,
        c2x: 6,
        c2y: 0,
        r2: 5,
        la: 1,
        lb: 0,
        lc: -3,
      ),
      distractors: const ['x=0', 'x=6', 'y=0', 'x+y=3'],
    ),
    // 2. 수평 공통현
    _geoMc4(
      stem: '두 원 x²+y²=25 와 x²+(y-4)²=9 의 교점을 지나는 직선의 방정식은?',
      correct: 'y=4',
      explanation:
          '【가감법】 ②: x²+y²−8y+16=9 → x²+y²=8y−7\n'
          '①−②: 25=8y−7 → 8y=32 → y=4\n\n'
          '【교점】 (3,4),(−3,4) → y=4.',
      extras: _twoCirclesExtras(
        relation: 'chord',
        caption: '공통현 y=4',
        c1x: 0,
        c1y: 0,
        r1: 5,
        c2x: 0,
        c2y: 4,
        r2: 3,
        la: 0,
        lb: 1,
        lc: -4,
      ),
      distractors: const ['y=0', 'x=0', 'y=5', 'x+y=4'],
    ),
    // 3
    _geoMc4(
      stem: '두 원 x²+y²=13 와 (x-3)²+y²=4 의 공통현의 방정식은?',
      correct: 'x=3',
      explanation:
          '②: x²−6x+9+y²=4 → x²+y²=6x−5\n'
          '①−②: 13=6x−5 → 6x=18 → x=3\n'
          'x²·y² 제거 → 공통현 x=3.',
      extras: _twoCirclesExtras(
        relation: 'chord',
        caption: '공통현 x=3',
        c1x: 0,
        c1y: 0,
        r1: sqrt(13),
        c2x: 3,
        c2y: 0,
        r2: 2,
        la: 1,
        lb: 0,
        lc: -3,
      ),
      distractors: const ['x=0', 'y=0', 'x=2', 'x+y=3'],
    ),
    // 4
    _geoMc4(
      stem: '두 원 x²+y²=50 와 x²+(y-5)²=25 의 교점을 지나는 직선의 방정식은?',
      correct: 'y=5',
      explanation:
          '②: x²+y²−10y+25=25 → x²+y²=10y\n'
          '①−②: 50=10y → y=5\n'
          '공통현 y=5.',
      extras: _twoCirclesExtras(
        relation: 'chord',
        caption: '공통현 y=5',
        c1x: 0,
        c1y: 0,
        r1: sqrt(50),
        c2x: 0,
        c2y: 5,
        r2: 5,
        la: 0,
        lb: 1,
        lc: -5,
      ),
      distractors: const ['y=0', 'x=5', 'y=√50', 'x+y=5'],
    ),
    // 5. 전개형 가감 — 정수 계수 공통현
    // ① x²+y²−2x−4y−4=0 → (x−1)²+(y−2)²=9, C(1,2) r=3
    // ② x²+y²−8x−4y+11=0 → (x−4)²+(y−2)²=9, C(4,2) r=3
    // ①−②: (−2x+8x)+(−4+−11? F: −4−11=−15) wait
    // ①−②: −2x−(−8x) + (−4y−(−4y)) + (−4−11)=0
    // 6x −15=0 → 2x−5=0 → x=5/2
    _geoMc4(
      stem: '두 원 x²+y²-2x-4y-4=0 과 x²+y²-8x-4y+11=0 의 공통현의 방정식은?',
      correct: '2x-5=0',
      explanation:
          '【가감법】 ①−②:\n'
          '(−2x+8x) + (−4y+4y) + (−4−11)=0\n'
          '6x − 15 = 0 → 2x−5=0 (또는 x=5/2)\n\n'
          'x²·y² 이 한 번에 사라져 직선(공통현)이 된다.\n'
          '중심 (1,2),(4,2) 의 중점이 x=2.5 인 것과 일치.',
      extras: _twoCirclesExtras(
        relation: 'chord',
        caption: '공통현 2x−5=0',
        c1x: 1,
        c1y: 2,
        r1: 3,
        c2x: 4,
        c2y: 2,
        r2: 3,
        la: 2,
        lb: 0,
        lc: -5,
      ),
      distractors: const ['2x-5=1', 'x-y=0', 'y=2', 'x=1'],
    ),
    // 6. 기울기 있는 공통현
    // ① x²+y²=5  ② (x-2)²+(y-2)²=5
    // ②: x²−4x+4+y²−4y+4=5 → x²+y²=4x+4y−3
    // ①−: 5=4x+4y−3 → 4x+4y=8 → x+y=2
    _geoMc4(
      stem: '두 원 x²+y²=5 와 (x-2)²+(y-2)²=5 의 교점을 지나는 직선의 방정식은?',
      correct: 'x+y-2=0',
      explanation:
          '【가감법】 ②: x²−4x+4+y²−4y+4=5 → x²+y²=4x+4y−3\n'
          '①−②: 5=4x+4y−3 → 4x+4y=8 → x+y=2\n'
          '즉 x+y−2=0 (공통현).\n\n'
          '【교점 확인】 x+y=2, x²+(2−x)²=5 → 2x²−4x−1=0 …\n'
          '두 교점이 모두 x+y=2 위에 있다.',
      extras: _twoCirclesExtras(
        relation: 'chord',
        caption: '공통현 x+y=2',
        c1x: 0,
        c1y: 0,
        r1: sqrt(5),
        c2x: 2,
        c2y: 2,
        r2: sqrt(5),
        la: 1,
        lb: 1,
        lc: -2,
      ),
      distractors: const ['x-y=0', 'x+y=0', '2x+y=2', 'x+2y=2'],
    ),
    // 7. 전개형
    // ① x²+y²+2x−4y−4=0 → (x+1)²+(y−2)²=9
    // ② x²+y²−4x+2y−4=0 → (x−2)²+(y+1)²=9
    // ①−②: 6x−6y=0 → x−y=0
    _geoMc4(
      stem: '두 원 x²+y²+2x-4y-4=0 과 x²+y²-4x+2y-4=0 의 공통현의 방정식은?',
      correct: 'x-y=0',
      explanation:
          '【가감법】 ①−②:\n'
          '(2x+4x) + (−4y−2y) + (−4−(−4))? \n'
          '①: …+2x−4y−4=0\n'
          '②: …−4x+2y−4=0\n'
          '①−②: (2x−(−4x))+(−4y−2y)+(−4−(−4))=0\n'
          '6x − 6y = 0 → x−y=0\n\n'
          '교점을 구하지 않고도 공통현을 얻는다.',
      extras: _twoCirclesExtras(
        relation: 'chord',
        caption: '공통현 x=y',
        c1x: -1,
        c1y: 2,
        r1: 3,
        c2x: 2,
        c2y: -1,
        r2: 3,
        la: 1,
        lb: -1,
        lc: 0,
      ),
      distractors: const ['x+y=0', 'x-y=1', '2x-y=0', 'y=0'],
    ),
    // 8. 표준형 대칭
    _geoMc4(
      stem: '두 원 x²+y²=25 와 (x-8)²+y²=25 의 공통현의 방정식은?',
      correct: 'x=4',
      explanation:
          '②: x²−16x+64+y²=25 → x²+y²=16x−39\n'
          '①−: 25=16x−39 → 16x=64 → x=4\n'
          '공통현 x=4 (두 중심의 중점 수직이등분선).',
      extras: _twoCirclesExtras(
        relation: 'chord',
        caption: '공통현 x=4',
        c1x: 0,
        c1y: 0,
        r1: 5,
        c2x: 8,
        c2y: 0,
        r2: 5,
        la: 1,
        lb: 0,
        lc: -4,
      ),
      distractors: const ['x=0', 'x=8', 'y=4', 'x=5'],
    ),
    // 9. 기울기 공통현 2
    // ① x²+y²=10  ② (x-4)²+y²=10
    // ②: x²−8x+16+y²=10 → x²+y²=8x−6
    // ①−: 10=8x−6 → 8x=16 → x=2
    _geoMc4(
      stem: '두 원 x²+y²=10 와 (x-4)²+y²=10 의 교점을 지나는 직선의 방정식은?',
      correct: 'x=2',
      explanation:
          '【가감법】 ②: x²−8x+16+y²=10 → x²+y²=8x−6\n'
          '①−②: 10=8x−6 → 8x=16 → x=2\n'
          '공통현 x=2.',
      extras: _twoCirclesExtras(
        relation: 'chord',
        caption: '공통현 x=2',
        c1x: 0,
        c1y: 0,
        r1: sqrt(10),
        c2x: 4,
        c2y: 0,
        r2: sqrt(10),
        la: 1,
        lb: 0,
        lc: -2,
      ),
      distractors: const ['x=0', 'x=4', 'y=2', 'x+y=2'],
    ),
    // 10. 전개형 수직
    // ① x²+y²−6x=0 → (x−3)²+y²=9
    // ② x²+y²−2x−8=0 → (x−1)²+y²=9
    // ①−②: −4x+8=0 → x=2
    _geoMc4(
      stem: '두 원 x²+y²-6x=0 과 x²+y²-2x-8=0 의 공통현의 방정식은?',
      correct: 'x=2',
      explanation:
          '【가감법】 ①−②: (−6x+2x) + (0−(−8))=0\n'
          '−4x + 8 = 0 → x=2\n'
          '전개형끼리 빼면 바로 공통현.',
      extras: _twoCirclesExtras(
        relation: 'chord',
        caption: '공통현 x=2',
        c1x: 3,
        c1y: 0,
        r1: 3,
        c2x: 1,
        c2y: 0,
        r2: 3,
        la: 1,
        lb: 0,
        lc: -2,
      ),
      distractors: const ['x=0', 'x=3', 'y=0', 'x=1'],
    ),
    // 11. 기울기 3x−4y
    // ① x²+y²=25  ② (x-3)²+(y-4)²=0? 접점 하나만 — use two points:
    // ② (x-6)²+(y-8)²=25 — d large
    // Better: ① x²+y²−2x−2y−7=0, ② x²+y²+2x−2y−7=0
    // ①: (x−1)²+(y−1)²=9  ②:(x+1)²+(y−1)²=9
    // ①−②: −4x=0 → x=0
    _geoMc4(
      stem: '두 원 x²+y²-2x-2y-7=0 과 x²+y²+2x-2y-7=0 의 공통현의 방정식은?',
      correct: 'x=0',
      explanation:
          '【가감법】 ①−②: (−2x−2x)+(−2y+2y)+(−7+7)=0\n'
          '−4x = 0 → x=0\n'
          'y축이 공통현 (두 중심 (−1? (1,1)과 (−1,1) 의 중선).',
      extras: _twoCirclesExtras(
        relation: 'chord',
        caption: '공통현 x=0',
        c1x: 1,
        c1y: 1,
        r1: 3,
        c2x: -1,
        c2y: 1,
        r2: 3,
        la: 1,
        lb: 0,
        lc: 0,
      ),
      distractors: const ['y=0', 'x=1', 'y=1', 'x+y=0'],
    ),
    // 12. 일반 일차
    // ① x²+y²=20  ② (x-2)²+(y-4)²=20
    // ②: x²−4x+4+y²−8y+16=20 → x²+y²=4x+8y
    // ①−: 20=4x+8y → x+2y=5
    _geoMc4(
      stem: '두 원 x²+y²=20 와 (x-2)²+(y-4)²=20 의 교점을 지나는 직선의 방정식은?',
      correct: 'x+2y-5=0',
      explanation:
          '【가감법】 ②: x²−4x+4+y²−8y+16=20 → x²+y²=4x+8y\n'
          '①−②: 20=4x+8y → x+2y=5\n'
          '즉 x+2y−5=0.\n\n'
          '교점을 일일이 구하지 않아도 된다.',
      extras: _twoCirclesExtras(
        relation: 'chord',
        caption: '공통현 x+2y=5',
        c1x: 0,
        c1y: 0,
        r1: sqrt(20),
        c2x: 2,
        c2y: 4,
        r2: sqrt(20),
        la: 1,
        lb: 2,
        lc: -5,
      ),
      distractors: const ['x+2y=0', '2x+y-5=0', 'x-2y-5=0', 'x+y-5=0'],
    ),
    // 13. 접할 때 공통현 = 접선의 특별 경우 (한 점)
    // 외접: x²+y²=9, (x-5)²+y²=4 → d=5=3+2, 접점 (3,0)
    // 공통현: ② x²−10x+25+y²=4 → x²+y²=10x−21
    // ①−: 9=10x−21 → 10x=30 → x=3  (접점 통과 수직선)
    _geoMc4(
      stem:
          '두 원 x²+y²=9 와 (x-5)²+y²=4 는 외접한다. '
          '접점을 지나는 “공통현”(①−②로 얻은 직선)의 방정식은?',
      correct: 'x=3',
      explanation:
          '외접이어도 가감법 ①−② 는 성립한다 (중근 공통현=접점에서의 공통접선과 수직 등).\n'
          '②: x²−10x+25+y²=4 → x²+y²=10x−21\n'
          '①−: 9=10x−21 → x=3\n'
          '접점 (3,0)이 이 직선 위에 있다.',
      extras: _twoCirclesExtras(
        relation: 'chord',
        caption: '외접 · x=3',
        c1x: 0,
        c1y: 0,
        r1: 3,
        c2x: 5,
        c2y: 0,
        r2: 2,
        la: 1,
        lb: 0,
        lc: -3,
      ),
      distractors: const ['x=0', 'x=5', 'y=0', 'x=2'],
    ),
    // 14. 선택: 가감 vs 교점
    _geoMc4(
      stem: '두 원 x²+y²=25, (x-6)²+y²=25 에 대해 옳은 설명은?',
      correct: '①−②를 하면 공통현 x=3 을 바로 얻는다',
      explanation:
          '가감법으로 x²·y² 를 없애면 공통현(교점을 지나는 직선)이 된다.\n'
          '교점을 구한 뒤 두 점으로 직선을 구해도 결과는 같다.',
      extras: _twoCirclesExtras(
        relation: 'chord',
        caption: '가감법 = 공통현',
        c1x: 0,
        c1y: 0,
        r1: 5,
        c2x: 6,
        c2y: 0,
        r2: 5,
        la: 1,
        lb: 0,
        lc: -3,
      ),
      distractors: const [
        '①−②를 하면 원의 방정식이 된다',
        '공통현을 구하려면 반드시 교점 좌표가 필요하다',
        '①+②를 해야 공통현이 나온다',
      ],
    ),
  ];

  // ═══════ H-GEO-49: 원의 접선 (기울기 m · 원 위 · 원 밖 · 응용) ═══════
  //
  // 원 x²+y²=r² 에 접하고 기울기가 m 인 직선
  //   y = mx ± r√(1+m²)
  // 또는 y=mx+c 가 접할 조건: c² = r²(1+m²)
  // (거리 d=r 에서 유도: |c|/√(1+m²)=r)
  //
  // 중심 (a,b): y−b = m(x−a) ± r√(1+m²)

  /// 접선 도형: relation=one, 직선 mx−y+c=0 형태로 markedSides 구성
  GeometryDiagramExtras _tangentSlopeExtras({
    required String caption,
    required num cx,
    required num cy,
    required num r,
    required num m,
    required num c, // y절편 (원점이면 y=mx+c 의 c)
  }) {
    String n(num v) {
      if (v is int || v == v.roundToDouble()) return '${v.round()}';
      final s = v.toStringAsFixed(3);
      return s.replaceFirst(RegExp(r'\.?0+$'), '');
    }

    // mx − y + c = 0
    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.circleLineRelation,
      labels: ['one', caption],
      markedSides: [n(cx), n(cy), n(r), n(m), '-1', n(c)],
      role: GeometryDiagramRole.scaffold,
    );
  }

  List<MathProblem> _circleTangentSlopeMPool() {
    // 전부 4지선다(_geoMc4).
    // 원점 중심(x²+y²=r²) 약 절반 + 비원점 중심 (x−a)²+(y−b)²=r² 약 절반.
    return [
      // ════════ 원점 중심 ════════
      // 1. 공식
      _geoMc4(
        stem: '원 x²+y²=r² 에 접하고 기울기가 m 인 직선의 방정식은?',
        correct: 'y=mx±r√(1+m²)',
        explanation:
            '【유도】 y=mx+c → mx−y+c=0, d=r:\n'
            'd = |c|/√(m²+1) = r → c = ±r√(1+m²)\n'
            '따라서 y=mx±r√(1+m²).',
        extras: _tangentSlopeExtras(
          caption: 'y=mx±r√(1+m²)',
          cx: 0,
          cy: 0,
          r: 3,
          m: 1,
          c: 3 * sqrt(2),
        ),
        distractors: const [
          'y=mx±r√(1−m²)',
          'y=mx±r(1+m²)',
          'y=m(x±r)',
          'y=mx±√(r²+m²)',
        ],
      ),
      // 2. 접 조건
      _geoMc4(
        stem: '원 x²+y²=r² 와 직선 y=mx+c 가 접할 조건은?',
        correct: 'c²=r²(1+m²)',
        explanation:
            'd = |c|/√(1+m²) = r\n'
            '양변 제곱: c² = r²(1+m²).',
        extras: _tangentSlopeExtras(
          caption: 'c²=r²(1+m²)',
          cx: 0,
          cy: 0,
          r: 2,
          m: 1,
          c: 2 * sqrt(2),
        ),
        distractors: const ['c²=r²(1−m²)', 'c=r(1+m²)', 'c²=r²+m²', 'c²=r²m²'],
      ),
      // 3. 수치 m=1
      _geoMc4(
        stem: '원 x²+y²=2 에 접하고 기울기가 1인 직선의 방정식은?',
        correct: 'y=x±2',
        explanation:
            'r=√2, m=1\n'
            'y = x ± √2·√2 = x ± 2.',
        extras: _tangentSlopeExtras(
          caption: 'y=x±2',
          cx: 0,
          cy: 0,
          r: sqrt(2),
          m: 1,
          c: 2,
        ),
        distractors: const ['y=x±√2', 'y=x±1', 'y=x±2√2', 'y=x±√(1+1)'],
      ),
      // 4. m=0 수평
      _geoMc4(
        stem: '원 x²+y²=9 에 접하고 기울기가 0인 직선의 방정식은?',
        correct: 'y=±3',
        explanation: 'm=0, r=3 → y = ±r√(1+0) = ±3.',
        extras: _circleLineExtras(
          relation: 'one',
          caption: 'y=±3 (m=0)',
          cx: 0,
          cy: 0,
          r: 3,
          la: 0,
          lb: 1,
          lc: -3,
        ),
        distractors: const ['x=±3', 'y=±9', 'y=0', 'y=±√3'],
      ),
      // 5. m=3/4
      _geoMc4(
        stem: '원 x²+y²=25 에 접하고 기울기가 3/4 인 직선의 방정식은?',
        correct: 'y=(3/4)x±(25/4)',
        explanation:
            'r=5, m=3/4\n'
            'c = ±5√(25/16) = ±25/4\n'
            '→ y=(3/4)x±(25/4).',
        extras: _circleLineExtras(
          relation: 'one',
          caption: 'm=3/4 · 접선',
          cx: 0,
          cy: 0,
          r: 5,
          la: 3,
          lb: -4,
          lc: 25,
        ),
        distractors: const [
          'y=(3/4)x±5',
          'y=(3/4)x±5/4',
          'y=(3/4)x±25',
          'y=(4/3)x±25/4',
        ],
      ),
      // 6. k²
      _geoMc4(
        stem: '원 x²+y²=4 와 직선 y=x+k 가 접할 때 k² 의 값은?',
        correct: '8',
        explanation: 'k² = r²(1+m²) = 4(1+1) = 8.',
        extras: _tangentSlopeExtras(
          caption: 'k²=8',
          cx: 0,
          cy: 0,
          r: 2,
          m: 1,
          c: 2 * sqrt(2),
        ),
        distractors: const ['4', '2', '16', '√8'],
      ),
      // 7. m=√3
      _geoMc4(
        stem: '원 x²+y²=25 에 접하고 기울기가 √3 인 직선의 방정식은?',
        correct: 'y=√3 x±10',
        explanation: 'c = ±5√(1+3) = ±10 → y=√3 x±10.',
        extras: _tangentSlopeExtras(
          caption: 'y=√3 x±10',
          cx: 0,
          cy: 0,
          r: 5,
          m: sqrt(3),
          c: 10,
        ),
        distractors: const [
          'y=√3 x±5',
          'y=√3 x±5√3',
          'y=√3 x±25',
          'y=(1/√3)x±10',
        ],
      ),
      // 8. y절편 양수
      _geoMc4(
        stem: '원 x²+y²=9 에 접하고 기울기가 2인 직선 중 y절편이 양수인 것은?',
        correct: 'y=2x+3√5',
        explanation: 'c = ±3√5, y절편>0 → y=2x+3√5.',
        extras: _tangentSlopeExtras(
          caption: 'y=2x+3√5',
          cx: 0,
          cy: 0,
          r: 3,
          m: 2,
          c: 3 * sqrt(5),
        ),
        distractors: const ['y=2x−3√5', 'y=2x+3√3', 'y=2x+√5', 'y=2x+9'],
      ),
      // 9. |k|
      _geoMc4(
        stem: '원 x²+y²=16 와 직선 y=3x+k 가 접한다. |k| 의 값은?',
        correct: '4√10',
        explanation: '|k| = 4√(1+9) = 4√10.',
        extras: _tangentSlopeExtras(
          caption: '|k|=4√10',
          cx: 0,
          cy: 0,
          r: 4,
          m: 3,
          c: 4 * sqrt(10),
        ),
        distractors: const ['8√2', '√10', '16√10', '4'],
      ),
      // 10. m=-1
      _geoMc4(
        stem: '원 x²+y²=8 에 접하고 기울기가 −1인 직선의 방정식은?',
        correct: 'y=−x±4',
        explanation:
            'r=2√2, m=−1\n'
            'c = ±2√2·√2 = ±4 → y=−x±4.',
        extras: _tangentSlopeExtras(
          caption: 'y=−x±4',
          cx: 0,
          cy: 0,
          r: sqrt(8),
          m: -1,
          c: 4,
        ),
        distractors: const ['y=−x±2√2', 'y=−x±√8', 'y=−x±2', 'y=x±4'],
      ),

      // ════════ 비원점 중심 (객관식) ════════
      // 11. 비원점 공식
      _geoMc4(
        stem: '원 (x−α)²+(y−β)²=r² 에 접하고 기울기가 m 인 직선의 방정식은?',
        correct: 'y−β=m(x−α)±r√(1+m²)',
        explanation:
            '중심을 원점으로 평행이동한 뒤 원점 공식을 쓰고 되돌리면\n'
            'y−β = m(x−α) ± r√(1+m²).\n'
            '(α=β=0 이면 y=mx±r√(1+m²) 로 환원)',
        extras: _tangentSlopeExtras(
          caption: 'y−β=m(x−α)±…',
          cx: 2,
          cy: 1,
          r: 3,
          m: 1,
          c: -1 + 3 * sqrt(2),
        ),
        distractors: const [
          'y−β=m(x−α)±r√(1−m²)',
          'y=mx±r√(1+m²)',
          'y−β=m(x−α)±r',
          'y−β=m(x+α)±r√(1+m²)',
        ],
      ),
      // 12. m=0 수평 — 중심 (1,2)
      _geoMc4(
        stem: '원 (x-1)²+(y-2)²=4 에 접하고 기울기가 0인 직선의 방정식은?',
        correct: 'y=4 또는 y=0',
        explanation:
            '중심 (1,2), r=2, m=0\n'
            'y−2 = ±2 → y=4 또는 y=0.',
        extras: _circleLineExtras(
          relation: 'one',
          caption: '수평 접선 y=4,0',
          cx: 1,
          cy: 2,
          r: 2,
          la: 0,
          lb: 1,
          lc: -4,
        ),
        distractors: const ['y=2', 'y=±2', 'y=3 또는 y=1', 'x=3 또는 x=−1'],
      ),
      // 13. m=1 — 중심 (2,1)
      _geoMc4(
        stem: '원 (x-2)²+(y-1)²=9 에 접하고 기울기가 1인 직선의 방정식은?',
        correct: 'y=x−1±3√2',
        explanation:
            '중심 (2,1), r=3, m=1\n'
            'y−1 = (x−2) ± 3√2\n'
            'y = x−1 ± 3√2.',
        extras: _tangentSlopeExtras(
          caption: 'y=x−1±3√2',
          cx: 2,
          cy: 1,
          r: 3,
          m: 1,
          c: -1 + 3 * sqrt(2),
        ),
        distractors: const ['y=x±3√2', 'y=x−2±3√2', 'y=x−1±√2', 'y=x+1±3√2'],
      ),
      // 14. m=0 — 중심 (−1,3)
      _geoMc4(
        stem: '원 (x+1)²+(y-3)²=4 에 접하고 기울기가 0인 직선의 방정식은?',
        correct: 'y=5 또는 y=1',
        explanation:
            '중심 (−1,3), r=2, m=0\n'
            'y−3 = ±2 → y=5 또는 y=1.',
        extras: _circleLineExtras(
          relation: 'one',
          caption: 'y=5, y=1',
          cx: -1,
          cy: 3,
          r: 2,
          la: 0,
          lb: 1,
          lc: -5,
        ),
        distractors: const ['y=3', 'y=±2', 'y=4 또는 y=2', 'x=1 또는 x=−3'],
      ),
      // 15. m=2 — 중심 (2,−1), r=√5 → 깔끔한 정수
      // y+1 = 2(x−2) ± √5·√5 = 2x−4 ± 5
      // y = 2x−5 ± 5 → y=2x 또는 y=2x−10
      _geoMc4(
        stem: '원 (x-2)²+(y+1)²=5 에 접하고 기울기가 2인 직선의 방정식은?',
        correct: 'y=2x 또는 y=2x−10',
        explanation:
            '중심 (2,−1), r=√5, m=2\n'
            'y−(−1) = 2(x−2) ± √5·√(1+4)\n'
            'y+1 = 2x−4 ± 5\n'
            'y = 2x−5 ± 5 → y=2x 또는 y=2x−10.',
        extras: _tangentSlopeExtras(
          caption: 'y=2x, y=2x−10',
          cx: 2,
          cy: -1,
          r: sqrt(5),
          m: 2,
          c: 0, // y=2x
        ),
        distractors: const [
          'y=2x±5',
          'y=2(x−2)±√5',
          'y=2x−1±5',
          'y=2x+1 또는 y=2x−9',
        ],
      ),
      // 16. m=1 — 중심 (1,1), r=√2 → y=x±2
      // y−1 = (x−1) ± √2·√2 = x−1 ± 2 → y = x ± 2
      _geoMc4(
        stem: '원 (x-1)²+(y-1)²=2 에 접하고 기울기가 1인 직선의 방정식은?',
        correct: 'y=x±2',
        explanation:
            '중심 (1,1), r=√2, m=1\n'
            'y−1 = (x−1) ± √2·√2 = x−1 ± 2\n'
            'y = x ± 2.',
        extras: _tangentSlopeExtras(
          caption: 'y=x±2',
          cx: 1,
          cy: 1,
          r: sqrt(2),
          m: 1,
          c: 2,
        ),
        distractors: const ['y=x±√2', 'y=x−1±2', 'y=x±1', 'y=(x−1)±√2'],
      ),
      // 17. m=−1 — 중심 (−2,1)
      // y−1 = −1(x+2) ± 3√2 = −x−2 ± 3√2
      // y = −x −1 ± 3√2
      _geoMc4(
        stem: '원 (x+2)²+(y-1)²=9 에 접하고 기울기가 −1인 직선의 방정식은?',
        correct: 'y=−x−1±3√2',
        explanation:
            '중심 (−2,1), r=3, m=−1\n'
            'y−1 = −(x+2) ± 3√2\n'
            'y−1 = −x−2 ± 3√2\n'
            'y = −x−1 ± 3√2.',
        extras: _tangentSlopeExtras(
          caption: 'y=−x−1±3√2',
          cx: -2,
          cy: 1,
          r: 3,
          m: -1,
          c: -1 + 3 * sqrt(2),
        ),
        distractors: const [
          'y=−x±3√2',
          'y=−x+1±3√2',
          'y=−x−2±3√2',
          'y=x−1±3√2',
        ],
      ),
      // 18. 한쪽만 — y절편이 더 큰 접선
      // (x−3)²+(y−2)²=4, m=0 → y=4 또는 y=0, 큰 쪽 y=4
      _geoMc4(
        stem:
            '원 (x-3)²+(y-2)²=4 에 접하고 기울기가 0인 직선 중 '
            'y절편이 더 큰 것은?',
        correct: 'y=4',
        explanation:
            '중심 (3,2), r=2, m=0\n'
            'y−2 = ±2 → y=4 또는 y=0\n'
            'y절편이 더 큰 것: y=4.',
        extras: _circleLineExtras(
          relation: 'one',
          caption: 'y=4 (위쪽)',
          cx: 3,
          cy: 2,
          r: 2,
          la: 0,
          lb: 1,
          lc: -4,
        ),
        distractors: const ['y=0', 'y=2', 'y=6', 'x=5'],
      ),
      // 19. m=√3 — 중심 (1,2), r=2
      // y−2 = √3(x−1) ± 2√(1+3) = √3(x−1) ± 2·2 = √3(x−1) ± 4
      _geoMc4(
        stem: '원 (x-1)²+(y-2)²=4 에 접하고 기울기가 √3 인 직선의 방정식은?',
        correct: 'y−2=√3(x−1)±4',
        explanation:
            '중심 (1,2), r=2, m=√3\n'
            'y−2 = √3(x−1) ± 2√(1+3) = √3(x−1) ± 2·2 = √3(x−1) ± 4.',
        extras: _tangentSlopeExtras(
          caption: 'm=√3 · 비원점',
          cx: 1,
          cy: 2,
          r: 2,
          m: sqrt(3),
          // y = √3 x + (2−√3) + 4  (한 쪽)
          c: 2 - sqrt(3) + 4,
        ),
        distractors: const [
          'y−2=√3(x−1)±2',
          'y=√3 x±4',
          'y−2=√3(x−1)±2√3',
          'y−1=√3(x−2)±4',
        ],
      ),
      // 20. 오개념: 원점 공식 그대로 쓰면 안 됨
      _geoMc4(
        stem:
            '원 (x-2)²+(y-3)²=9 에 접하고 기울기가 1인 접선을 구할 때 '
            '올바른 방법은?',
        correct: 'y−3=(x−2)±3√2 를 쓴다',
        explanation:
            '중심이 (0,0)이 아니므로 y=x±3√2 가 아니다.\n'
            '일반형 y−β = m(x−α) ± r√(1+m²) 사용:\n'
            'y−3 = 1·(x−2) ± 3√2.',
        extras: _tangentSlopeExtras(
          caption: '비원점 → 평행이동',
          cx: 2,
          cy: 3,
          r: 3,
          m: 1,
          c: 1 + 3 * sqrt(2), // y=x+1±3√2 중 +
        ),
        distractors: const [
          'y=x±3√2 를 쓴다 (원점 공식 그대로)',
          'y−2=(x−3)±3√2 를 쓴다',
          'y=x±3 를 쓴다',
          '접선은 한 개뿐이다',
        ],
      ),
      // ════════ 원 위의 점 접선 (원점) ════════
      // 21. 공식
      _geoMc4(
        stem: '【원 위】 원 x²+y²=r² 위의 점 (x₁, y₁)에서의 접선의 방정식은?',
        correct: 'x₁x+y₁y=r²',
        explanation:
            '【유도】 접선은 반지름에 수직.\n'
            '중심 (0,0)→접점 (x₁,y₁) 방향과 접선 위 점 (x,y)의 내적:\n'
            'x₁(x−x₁)+y₁(y−y₁)=0 → x₁x+y₁y=x₁²+y₁²=r².',
        extras: _circleLineExtras(
          relation: 'one',
          caption: '원 위 (x₁,y₁)',
          cx: 0,
          cy: 0,
          r: 5,
          la: 3,
          lb: 4,
          lc: -25,
        ),
        distractors: const [
          'x₁x−y₁y=r²',
          'x₁x+y₁y=x₁²+y₁² (원 안 점도 동일 꼴만)',
          'x/x₁+y/y₁=1',
          'y−y₁=m(x−x₁) 만 쓴다',
        ],
      ),
      // 22. (3,4) on x²+y²=25
      _geoMc4(
        stem: '【원 위】 원 x²+y²=25 위의 점 (3, 4)에서의 접선의 방정식은?',
        correct: '3x+4y=25',
        explanation:
            '원 위 점이므로 x₁x+y₁y=r²\n'
            '3x+4y=25.',
        extras: _circleLineExtras(
          relation: 'one',
          caption: '3x+4y=25',
          cx: 0,
          cy: 0,
          r: 5,
          la: 3,
          lb: 4,
          lc: -25,
        ),
        distractors: const ['3x+4y=0', '3x−4y=25', '4x+3y=25', 'x+y=5'],
      ),
      // 23. (5,12) on x²+y²=169
      _geoMc4(
        stem: '【원 위】 원 x²+y²=169 위의 점 (5, 12)에서의 접선의 방정식은?',
        correct: '5x+12y=169',
        explanation: '5x+12y=r²=169.',
        extras: _circleLineExtras(
          relation: 'one',
          caption: '5x+12y=169',
          cx: 0,
          cy: 0,
          r: 13,
          la: 5,
          lb: 12,
          lc: -169,
        ),
        distractors: const ['5x+12y=13', '12x+5y=169', '5x−12y=169', 'x+y=13'],
      ),
      // 24. (0,4) 수평
      _geoMc4(
        stem: '【원 위】 원 x²+y²=16 위의 점 (0, 4)에서의 접선의 방정식은?',
        correct: 'y=4',
        explanation: '0·x+4y=16 → y=4.',
        extras: _circleLineExtras(
          relation: 'one',
          caption: 'y=4',
          cx: 0,
          cy: 0,
          r: 4,
          la: 0,
          lb: 1,
          lc: -4,
        ),
        distractors: const ['x=4', 'y=0', 'y=16', 'x+y=4'],
      ),
      // 25. 비원점 공식
      _geoMc4(
        stem: '【원 위】【중심≠원점】 원 (x−a)²+(y−b)²=r² 위의 점 (x₁, y₁)에서의 접선은?',
        correct: '(x−a)(x₁−a)+(y−b)(y₁−b)=r²',
        explanation:
            '중심을 원점으로 평행이동하면 접점은 (x₁−a, y₁−b).\n'
            '원점 공식 X₁X+Y₁Y=r² 을 되돌리면\n'
            '(x−a)(x₁−a)+(y−b)(y₁−b)=r².',
        extras: _circleLineExtras(
          relation: 'one',
          caption: '비원점 · 원 위',
          cx: 1,
          cy: 2,
          r: 5,
          la: 3,
          lb: 4,
          lc: -36,
        ),
        distractors: const [
          'x₁x+y₁y=r² (중심을 무시)',
          '(x−a)(x₁+a)+(y−b)(y₁+b)=r²',
          '(x−a)(x₁−a)+(y−b)(y₁−b)=0',
          'y−b=m(x−a) 만 쓴다',
        ],
      ),
      // 26. (x-1)²+(y-2)²=25, (4,6)
      _geoMc4(
        stem: '【원 위】【중심≠원점】 원 (x-1)²+(y-2)²=25 위의 점 (4, 6)에서의 접선은?',
        correct: '3x+4y=36',
        explanation:
            '(x−1)(4−1)+(y−2)(6−2)=25\n'
            '3(x−1)+4(y−2)=25\n'
            '3x−3+4y−8=25 → 3x+4y=36.',
        extras: _circleLineExtras(
          relation: 'one',
          caption: '3x+4y=36',
          cx: 1,
          cy: 2,
          r: 5,
          la: 3,
          lb: 4,
          lc: -36,
        ),
        distractors: const ['3x+4y=25', '4x+6y=25', 'x+y=10', '3x+4y=0'],
      ),
      // 27. (x-2)²+(y+1)²=5, (4,0)
      _geoMc4(
        stem: '【원 위】【중심≠원점】 원 (x-2)²+(y+1)²=5 위의 점 (4, 0)에서의 접선은?',
        correct: '2x+y=8',
        explanation:
            '중심 (2, −1), 접점 (4, 0)\n'
            '(x−2)(2)+(y+1)(1)=5\n'
            '2x−4+y+1=5 → 2x+y=8.',
        extras: _circleLineExtras(
          relation: 'one',
          caption: '2x+y=8',
          cx: 2,
          cy: -1,
          r: sqrt(5),
          la: 2,
          lb: 1,
          lc: -8,
        ),
        distractors: const ['2x+y=5', '4x=5', 'x+y=4', '2x−y=8'],
      ),
      // 28. (x+1)²+(y-3)²=16, (3,3) 수직
      _geoMc4(
        stem: '【원 위】【중심≠원점】 원 (x+1)²+(y-3)²=16 위의 점 (3, 3)에서의 접선은?',
        correct: 'x=3',
        explanation:
            '중심 (−1, 3), 접점 (3, 3) → 같은 높이, 반지름이 수평.\n'
            '접선은 수직선 x=3.\n'
            '(x+1)(4)+(y−3)(0)=16 → x+1=4 → x=3.',
        extras: _circleLineExtras(
          relation: 'one',
          caption: 'x=3',
          cx: -1,
          cy: 3,
          r: 4,
          la: 1,
          lb: 0,
          lc: -3,
        ),
        distractors: const ['y=3', 'x=−1', 'x=4', 'x+y=6'],
      ),

      // ════════ 원 밖의 점 접선 ════════
      // 29. 쌍 공식 T²=SS₁
      _geoMc4(
        stem: '【원 밖】 원 x²+y²=r² 밖의 점 (x₁, y₁)에서 그은 두 접선을 한 식으로 쓰면?',
        correct: '(x₁x+y₁y−r²)²=(x²+y²−r²)(x₁²+y₁²−r²)',
        explanation:
            'S=x²+y²−r², T=x₁x+y₁y−r², S₁=x₁²+y₁²−r².\n'
            '두 접선의 쌍: T²=SS₁.',
        extras: _circleLineExtras(
          relation: 'one',
          caption: 'T²=SS₁',
          cx: 0,
          cy: 0,
          r: 3,
          la: 3,
          lb: -4,
          lc: 0,
        ),
        distractors: const [
          'x₁x+y₁y=r² (원 위 점 공식)',
          'T=S',
          'x₁x+y₁y=x₁²+y₁²',
          'S+T=S₁',
        ],
      ),
      // 30. 방법
      _geoMc4(
        stem: '【원 밖】 원 밖의 점 P에서 접선 방정식을 구할 때 옳은 방법은?',
        correct: '기울기 m으로 세운 직선에 d=r 을 쓰거나, 접점 공식과 P가 접선 위를 연립한다',
        explanation:
            '① y−y₁=m(x−x₁) 에 중심까지 거리 = r.\n'
            '② 접점 (x₀,y₀)을 두고 x₀x+y₀y=r², x₀x₁+y₀y₁=r², x₀²+y₀²=r².\n'
            '③ 두 접선을 한 식 T²=SS₁.',
        extras: _circleLineExtras(
          relation: 'one',
          caption: '원 밖 → 두 접선',
          cx: 0,
          cy: 0,
          r: 3,
          la: 0,
          lb: 1,
          lc: -5,
        ),
        distractors: const [
          'x₁x+y₁y=r² 를 P에 그대로 쓴다 (원 위 공식)',
          '접선은 항상 한 개뿐이다',
          '중심과 P를 이은 직선이 곧 접선이다',
          '넓이 공식만 쓰면 된다',
        ],
      ),
      // 31. x²+y²=9, (5,0)
      _geoMc4(
        stem: '【원 밖】 원 x²+y²=9 밖의 점 (5, 0)에서 그은 접선의 방정식은?',
        correct: 'y=±(3/4)(x−5)',
        explanation:
            'y=m(x−5) → mx−y−5m=0\n'
            '|−5m|/√(m²+1)=3 → 25m²=9(m²+1)\n'
            '16m²=9 → m=±3/4\n'
            'y=±(3/4)(x−5).',
        extras: _circleLineExtras(
          relation: 'one',
          caption: 'm=±3/4',
          cx: 0,
          cy: 0,
          r: 3,
          la: 3,
          lb: -4,
          lc: -15,
        ),
        distractors: const ['y=±(4/3)(x−5)', '5x=9', 'y=±(3/4)x', 'y=±3(x−5)'],
      ),
      // 32. x²+y²=8, (4,0) — 직각
      _geoMc4(
        stem: '【원 밖】 원 x²+y²=8 밖의 점 (4, 0)에서 그은 접선의 방정식은?',
        correct: 'y=x−4 또는 y=−x+4',
        explanation:
            'y=m(x−4) → |−4m|/√(m²+1)=√8=2√2\n'
            '16m²=8(m²+1) → 2m²=m²+1 → m=±1\n'
            'y=x−4 또는 y=−x+4.',
        extras: _circleLineExtras(
          relation: 'one',
          caption: 'y=±(x−4)',
          cx: 0,
          cy: 0,
          r: sqrt(8),
          la: 1,
          lb: -1,
          lc: -4,
        ),
        distractors: const ['y=±2(x−4)', 'y=±√2(x−4)', '4x=8', 'y=±x'],
      ),
      // 33. x²+y²=25, (5,5) 수평·수직
      _geoMc4(
        stem: '【원 밖】 원 x²+y²=25 밖의 점 (5, 5)에서 그은 접선의 방정식은?',
        correct: 'x=5 또는 y=5',
        explanation:
            'x=5: 원점까지 거리 5=r → 접선.\n'
            'y=5: 마찬가지로 접선.\n'
            '접점은 (5, 0), (0, 5).',
        extras: _circleLineExtras(
          relation: 'one',
          caption: 'x=5, y=5',
          cx: 0,
          cy: 0,
          r: 5,
          la: 1,
          lb: 0,
          lc: -5,
        ),
        distractors: const ['x+y=5', '5x+5y=25', 'x=0 또는 y=0', 'y=x'],
      ),
      // 34. 접점
      _geoMc4(
        stem: '【원 밖】 원 x²+y²=25 밖의 점 (5, 5)에서 그은 접선의 접점은?',
        correct: '(5, 0)과 (0, 5)',
        explanation:
            '접선 x=5 와 원의 교점: 25+y²=25 → (5, 0).\n'
            '접선 y=5 와 원의 교점: x²+25=25 → (0, 5).',
        extras: _circleLineExtras(
          relation: 'one',
          caption: '접점 (5,0),(0,5)',
          cx: 0,
          cy: 0,
          r: 5,
          la: 0,
          lb: 1,
          lc: -5,
        ),
        distractors: const [
          '(5, 5)과 (0, 0)',
          '(3, 4)과 (4, 3)',
          '(5, 5) 한 점',
          '(−5, 0)과 (0, −5)',
        ],
      ),
      // 35. 비원점 원 밖 공식
      _geoMc4(
        stem: '【원 밖】【중심≠원점】 원 (x−α)²+(y−β)²=r² 밖의 점 P에서 접선을 구할 때 옳은 것은?',
        correct: '중심을 원점으로 옮긴 뒤 원점 공식을 쓰고 되돌린다',
        explanation:
            '평행이동 X=x−α, Y=y−β 로 원점 문제로 바꾼다.\n'
            '기울기 m이면 y−β=m(x−α)±r√(1+m²) 가 아니라,\n'
            'P를 지나는 직선에 d(중심, 직선)=r 을 쓴다.\n'
            '원 위 공식 x₁x+y₁y=r² 을 P에 그대로 쓰면 극선이지 접선이 아니다.',
        extras: _tangentSlopeExtras(
          caption: '원 밖 · 비원점',
          cx: 1,
          cy: 2,
          r: 2,
          m: 1.732,
          c: 6,
        ),
        distractors: const [
          'P의 좌표를 원 위 접선 공식에 그대로 대입한다',
          '항상 y=mx±r√(1+m²) 만 쓴다 (P를 안 씀)',
          '접선은 한 개뿐이다',
          '중심과 P를 이은 직선이 접선이다',
        ],
      ),
      // 36. (x-1)²+(y-2)²=4, (1,6)
      _geoMc4(
        stem: '【원 밖】【중심≠원점】 원 (x-1)²+(y-2)²=4 밖의 점 (1, 6)에서 그은 접선은?',
        correct: 'y−6=±√3(x−1)',
        explanation:
            '중심 (1, 2)와 P(1, 6)이 같은 수직선.\n'
            'y−6=m(x−1) → mx−y−m+6=0\n'
            'd((1,2), 직선)=|4|/√(m²+1)=2\n'
            '√(m²+1)=2 → m=±√3\n'
            'y−6=±√3(x−1).',
        extras: _tangentSlopeExtras(
          caption: 'y−6=±√3(x−1)',
          cx: 1,
          cy: 2,
          r: 2,
          m: 1.732,
          c: 6,
        ),
        distractors: const ['y−6=±2(x−1)', 'x=1', 'y=2±2', 'y−2=±√3(x−1)'],
      ),
      // 37. (x-2)²+(y-1)²=9, (2,7)
      _geoMc4(
        stem: '【원 밖】【중심≠원점】 원 (x-2)²+(y-1)²=9 밖의 점 (2, 7)에서 그은 접선은?',
        correct: 'y−7=±√3(x−2)',
        explanation:
            '중심 (2, 1), P(2, 7), d=6, r=3.\n'
            'y−7=m(x−2) → |6|/√(m²+1)=3\n'
            '√(m²+1)=2 → m=±√3.',
        extras: _tangentSlopeExtras(
          caption: 'y−7=±√3(x−2)',
          cx: 2,
          cy: 1,
          r: 3,
          m: 1.732,
          c: 7,
        ),
        distractors: const ['y−7=±3(x−2)', 'x=2', 'y−1=±√3(x−2)', 'y=7±3'],
      ),

      // ════════ 응용 1 · 2 · 3 ════════
      // 38. 응용1 — 원 위 한 공식, 깨끗한 수
      _geoMc4(
        stem: '【응용1】 원 x²+y²=25 위의 점 (3, 4)에서의 접선의 방정식은?',
        correct: '3x+4y=25',
        explanation:
            '응용1: 공식 하나, 깨끗한 수.\n'
            '원 위 → x₁x+y₁y=r² → 3x+4y=25.',
        extras: _circleLineExtras(
          relation: 'one',
          caption: '응용1 · 3x+4y=25',
          cx: 0,
          cy: 0,
          r: 5,
          la: 3,
          lb: 4,
          lc: -25,
        ),
        distractors: const [
          '3x+4y=7',
          '3x−4y=25',
          'x/3+y/4=1',
          'y−4=(3/4)(x−3)',
        ],
      ),
      // 39. 응용1 — 비원점 원 위
      _geoMc4(
        stem: '【응용1】 원 (x-1)²+(y-2)²=25 위의 점 (4, 6)에서의 접선은?',
        correct: '3x+4y=36',
        explanation:
            '응용1: 비원점 원 위 공식 한 번.\n'
            '3(x−1)+4(y−2)=25 → 3x+4y=36.',
        extras: _circleLineExtras(
          relation: 'one',
          caption: '응용1 · 비원점',
          cx: 1,
          cy: 2,
          r: 5,
          la: 3,
          lb: 4,
          lc: -36,
        ),
        distractors: const ['3x+4y=25', '4x+6y=25', 'x+y=10', '3x+4y=5'],
      ),
      // 40. 응용2 — 기울기 + 지나는 점
      _geoMc4(
        stem: '【응용2】 원 x²+y²=8 에 접하고 기울기가 1인 직선 중 점 (0, 4)를 지나는 것은?',
        correct: 'y=x+4',
        explanation:
            '응용2: 두 조건 (기울기 m=1, 점 (0, 4)).\n'
            'y=x±r√(1+1)=x±√8·√2=x±4.\n'
            '(0, 4)를 지나는 쪽: y=x+4.',
        extras: _tangentSlopeExtras(
          caption: '응용2 · y=x+4',
          cx: 0,
          cy: 0,
          r: sqrt(8),
          m: 1,
          c: 4,
        ),
        distractors: const ['y=x−4', 'y=x+2', 'y=x±√8', 'y=−x+4'],
      ),
      // 41. 응용2 — 원 위 + 중심≠원점
      _geoMc4(
        stem: '【응용2】 원 (x-2)²+(y-1)²=9 위의 점 (5, 1)에서의 접선의 방정식은?',
        correct: 'x=5',
        explanation:
            '응용2: 원 위 + 중심≠원점.\n'
            '(5−2)²+(1−1)²=9 이므로 원 위.\n'
            '3(x−2)+0·(y−1)=9 → x−2=3 → x=5.',
        extras: _circleLineExtras(
          relation: 'one',
          caption: '응용2 · x=5',
          cx: 2,
          cy: 1,
          r: 3,
          la: 1,
          lb: 0,
          lc: -5,
        ),
        distractors: const ['y=1', 'x=2', '3x=9', 'x+y=6'],
      ),
      // 42. 응용3 — k 조건
      _geoMc4(
        stem: '【응용3】 원 x²+y²=4 와 직선 y=x+k 가 접할 때 k² 의 값은?',
        correct: '8',
        explanation:
            '응용3: k 조건.\n'
            '접 조건 c²=r²(1+m²) → k²=4(1+1)=8.',
        extras: _tangentSlopeExtras(
          caption: '응용3 · k²=8',
          cx: 0,
          cy: 0,
          r: 2,
          m: 1,
          c: 2 * sqrt(2),
        ),
        distractors: const ['4', '2', '16', '√8'],
      ),
      // 43. 응용3 — 두 접선 사이 각
      _geoMc4(
        stem: '【응용3】 원 x²+y²=8 밖의 점 (4, 0)에서 그은 두 접선이 이루는 각은?',
        correct: '90°',
        explanation:
            '응용3: 두 접선 사이 각.\n'
            '접선 y=x−4, y=−x+4 의 기울기 곱이 1·(−1)=−1\n'
            '→ 두 접선은 수직, 각 90°.',
        extras: _circleLineExtras(
          relation: 'one',
          caption: '응용3 · 직각',
          cx: 0,
          cy: 0,
          r: sqrt(8),
          la: 1,
          lb: -1,
          lc: -4,
        ),
        distractors: const ['45°', '60°', '30°', '120°'],
      ),
      // 44. 응용3 — 접선 + 넓이
      _geoMc4(
        stem: '【응용3】 원 x²+y²=8 밖의 점 (4, 0)에서 그은 두 접선과 y축으로 둘러싸인 삼각형의 넓이는?',
        correct: '16',
        explanation:
            '응용3: 접선+넓이.\n'
            '접선 y=x−4, y=−x+4.\n'
            'y축 교점 (0, −4), (0, 4). 꼭짓점 (4, 0).\n'
            '밑변 8, 높이 4 → 넓이 (1/2)·8·4=16.',
        extras: _circleLineExtras(
          relation: 'one',
          caption: '응용3 · 넓이 16',
          cx: 0,
          cy: 0,
          r: sqrt(8),
          la: 1,
          lb: 1,
          lc: -4,
        ),
        distractors: const ['8', '32', '4', '12'],
      ),
      // 45. 응용3 — 접선 + 교점
      _geoMc4(
        stem: '【응용3】 원 x²+y²=25 밖의 점 (5, 5)에서 그은 두 접선의 교점은?',
        correct: '(5, 5)',
        explanation:
            '응용3: 접선+교점.\n'
            '두 접선 x=5, y=5 의 교점은 외부 점 (5, 5) 자신.',
        extras: _circleLineExtras(
          relation: 'one',
          caption: '응용3 · 교점 (5,5)',
          cx: 0,
          cy: 0,
          r: 5,
          la: 1,
          lb: 0,
          lc: -5,
        ),
        distractors: const ['(0, 0)', '(5, 0)', '(0, 5)', '(3, 4)'],
      ),
    ];
  }

  // ═══════ H-GEO-50: 평행이동 ═══════
  // 점 (x,y) → (x+a, y+b)
  // 그래프 y=f(x) → y=f(x−p)+q  (x축 +p, y축 +q)
  // 원 (x−α)²+(y−β)²=r² 을 (p,q) 만큼 → 중심 (α+p, β+q)

  GeometryDiagramExtras _transformPointExtras({
    required String caption,
    required num x0,
    required num y0,
    required num x1,
    required num y1,
  }) {
    String n(num v) {
      if (v is int || v == v.roundToDouble()) return '${v.round()}';
      return v.toString();
    }

    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.coordinateDivision,
      labels: ['translate', 'P', caption],
      markedSides: [n(x0), n(y0), n(x1), n(y1), '', '', n(x1), n(y1)],
      role: GeometryDiagramRole.scaffold,
    );
  }

  List<MathProblem> _parallelTranslationPool() => [
    _geoMc4(
      stem: '점 (2, −1)을 x축 방향으로 3, y축 방향으로 −2만큼 평행이동한 점의 좌표는?',
      correct: '(5, −3)',
      explanation:
          '【규칙】 (x,y) → (x+a, y+b)\n'
          'a=3, b=−2\n'
          '(2+3, −1+(−2)) = (5, −3).',
      extras: _transformPointExtras(
        caption: '(2,−1)→(5,−3)',
        x0: 2,
        y0: -1,
        x1: 5,
        y1: -3,
      ),
      distractors: const ['(5, 1)', '(-1, −3)', '(3, −2)', '(2, −3)'],
    ),
    _geoMc4(
      stem: '점 A(−3, 4)를 점 B(1, 1)로 보내는 평행이동의 이동량 (a, b)는?',
      correct: '(4, −3)',
      explanation:
          'A+ (a,b) = B\n'
          'a = 1−(−3) = 4,  b = 1−4 = −3\n'
          '이동량 (4, −3).',
      extras: _transformPointExtras(
        caption: 'A→B 이동량',
        x0: -3,
        y0: 4,
        x1: 1,
        y1: 1,
      ),
      distractors: const ['(-4, 3)', '(4, 3)', '(-2, 5)', '(1, 1)'],
    ),
    _geoMc4(
      stem: 'y = x² 의 그래프를 x축 방향으로 2, y축 방향으로 3만큼 평행이동한 식은?',
      correct: 'y=(x−2)²+3',
      explanation:
          '【그래프 평행이동】\n'
          'x축 +p, y축 +q → y = f(x−p)+q\n'
          'f(x)=x², p=2, q=3\n'
          '→ y = (x−2)² + 3.',
      extras: _circleExtras(
        type: 'standard',
        caption: '포물선 이동 (개념)',
        cx: 2,
        cy: 3,
        r: 1,
      ),
      distractors: const [
        'y=(x+2)²+3',
        'y=(x−2)²−3',
        'y=x²+2x+3',
        'y=(x−3)²+2',
      ],
    ),
    _geoMc4(
      stem: 'y = √x 를 x축 방향으로 −1, y축 방향으로 2만큼 평행이동한 식은?',
      correct: 'y=√(x+1)+2',
      explanation: 'p=−1, q=2 → y = f(x−(−1))+2 = √(x+1)+2.',
      extras: _transformPointExtras(
        caption: '√x 평행이동',
        x0: 0,
        y0: 0,
        x1: -1,
        y1: 2,
      ),
      distractors: const ['y=√(x−1)+2', 'y=√(x+1)−2', 'y=√x+1+2', 'y=√(x−2)+1'],
    ),
    _geoMc4(
      stem: '원 x²+y²=4 를 x축 방향으로 1, y축 방향으로 −2만큼 평행이동한 원의 방정식은?',
      correct: '(x−1)²+(y+2)²=4',
      explanation:
          '중심 (0,0) → (1, −2), r=2 불변\n'
          '(x−1)²+(y−(−2))²=4 → (x−1)²+(y+2)²=4.',
      extras: _circleExtras(
        type: 'standard',
        caption: '원 평행이동',
        cx: 1,
        cy: -2,
        r: 2,
      ),
      distractors: const [
        '(x+1)²+(y−2)²=4',
        '(x−1)²+(y−2)²=4',
        'x²+y²=4 그대로',
        '(x−1)²+(y+2)²=2',
      ],
    ),
    _geoMc4(
      stem: '원 (x−2)²+(y+1)²=9 를 벡터 (3, −1)만큼 평행이동한 원의 중심은?',
      correct: '(5, −2)',
      explanation:
          '원래 중심 (2, −1)\n'
          '→ (2+3, −1+(−1)) = (5, −2). 반지름 3 유지.',
      extras: _circleExtras(
        type: 'standard',
        caption: '중심 이동',
        cx: 5,
        cy: -2,
        r: 3,
      ),
      distractors: const ['(2, −1)', '(-1, 0)', '(5, 0)', '(3, −1)'],
    ),
    _geoMc4(
      stem: '직선 y=2x+1 을 x축 방향으로 1만큼만 평행이동한 식은?',
      correct: 'y=2(x−1)+1',
      explanation:
          'y=f(x) → y=f(x−1) (x축 +1)\n'
          'f(x)=2x+1 → y=2(x−1)+1 = 2x−1.\n'
          '(보기 중 이동 형태 그대로인 식 선택)',
      extras: _transformPointExtras(
        caption: '직선 x+1',
        x0: 0,
        y0: 1,
        x1: 1,
        y1: 1,
      ),
      distractors: const ['y=2(x+1)+1', 'y=2x+1+1', 'y=2x', 'x=2y+1'],
    ),
    _geoMc4(
      stem: '다음 중 “x축 방향으로 p, y축 방향으로 q만큼 평행이동”을 바르게 나타낸 것은?',
      correct: 'y=f(x−p)+q',
      explanation:
          '오른쪽으로 p → 식 안에서 x를 (x−p)로\n'
          '위로 q → 전체에 +q\n'
          '→ y = f(x−p)+q.',
      extras: _transformPointExtras(
        caption: 'y=f(x−p)+q',
        x0: 0,
        y0: 0,
        x1: 2,
        y1: 1,
      ),
      distractors: const [
        'y=f(x+p)+q',
        'y=f(x−p)−q',
        'y=f(x−q)+p',
        'x=f(y−p)+q',
      ],
    ),
    _geoMc4(
      stem:
          '점 (0, 0), (1, 0), (0, 1)을 모두 (2, −1)만큼 평행이동한 뒤 '
          '세 점의 무게중심 좌표는?',
      correct: '(7/3, −2/3)',
      explanation:
          '원래 무게중심 = ((0+1+0)/3, (0+0+1)/3) = (1/3, 1/3)\n'
          '평행이동은 무게중심도 같이 이동\n'
          '→ (1/3+2, 1/3−1) = (7/3, −2/3).',
      extras: _transformPointExtras(
        caption: '삼각형 이동 후 G',
        x0: 0,
        y0: 0,
        x1: 2,
        y1: -1,
      ),
      distractors: const ['(1/3, 1/3)', '(2, −1)', '(5/3, −1/3)', '(3, 0)'],
    ),
    _geoMc4(
      stem: 'y = |x| 를 y축 방향으로 −3만큼만 평행이동한 식은?',
      correct: 'y=|x|−3',
      explanation: 'p=0, q=−3 → y = |x| − 3.',
      extras: _transformPointExtras(
        caption: 'y=|x|−3',
        x0: 0,
        y0: 0,
        x1: 0,
        y1: -3,
      ),
      distractors: const ['y=|x−3|', 'y=|x+3|', 'y=|x|+3', 'y=−|x|−3'],
    ),
    _geoMc4(
      stem: '원 x²+y²+2x−4y−4=0 을 (1, 2)만큼 평행이동한 원의 반지름은?',
      correct: '3',
      explanation:
          '완전제곱: (x+1)²+(y−2)²=9 → r=3\n'
          '평행이동은 반지름을 바꾸지 않음 → r=3.',
      extras: _circleExtras(
        type: 'standard',
        caption: 'r 불변',
        cx: 0,
        cy: 0,
        r: 3,
      ),
      distractors: const ['√3', '9', '1', '2'],
    ),
    _geoMc4(
      stem: '함수 y=f(x)의 그래프를 왼쪽으로 3만큼 평행이동하면?',
      correct: 'y=f(x+3)',
      explanation:
          '왼쪽 = x축 방향 −3 → p=−3\n'
          'y = f(x−(−3)) = f(x+3).',
      extras: _transformPointExtras(
        caption: '왼쪽 3',
        x0: 0,
        y0: 0,
        x1: -3,
        y1: 0,
      ),
      distractors: const ['y=f(x−3)', 'y=f(x)+3', 'y=f(x)−3', 'y=f(3x)'],
    ),
  ];

  // ═══════ H-GEO-51: 대칭이동 ═══════
  // x축: (x,y)→(x,−y) / y=f(x)→y=−f(x)
  // y축: (x,y)→(−x,y) / y=f(x)→y=f(−x)
  // 원점: (x,y)→(−x,−y) / y=f(x)→y=−f(−x)
  // y=x: (x,y)→(y,x) / y=f(x)→x=f(y) (역함수)

  List<MathProblem> _reflectionTransformPool() => [
    _geoMc4(
      stem: '점 (3, −2)를 x축에 대하여 대칭이동한 점의 좌표는?',
      correct: '(3, 2)',
      explanation:
          '【x축 대칭】 (x, y) → (x, −y)\n'
          '(3, −2) → (3, −(−2)) = (3, 2).',
      extras: _transformPointExtras(
        caption: 'x축 대칭',
        x0: 3,
        y0: -2,
        x1: 3,
        y1: 2,
      ),
      distractors: const ['(-3, −2)', '(-3, 2)', '(2, −3)', '(3, −2)'],
    ),
    _geoMc4(
      stem: '점 (−4, 5)를 y축에 대하여 대칭이동한 점의 좌표는?',
      correct: '(4, 5)',
      explanation: '【y축 대칭】 (x,y)→(−x,y) → (4, 5).',
      extras: _transformPointExtras(
        caption: 'y축 대칭',
        x0: -4,
        y0: 5,
        x1: 4,
        y1: 5,
      ),
      distractors: const ['(-4, −5)', '(4, −5)', '(5, −4)', '(-5, 4)'],
    ),
    _geoMc4(
      stem: '점 (2, −3)를 원점에 대하여 대칭이동한 점의 좌표는?',
      correct: '(-2, 3)',
      explanation: '【원점 대칭】 (x,y)→(−x,−y) → (−2, 3).',
      extras: _transformPointExtras(
        caption: '원점 대칭',
        x0: 2,
        y0: -3,
        x1: -2,
        y1: 3,
      ),
      distractors: const ['(2, 3)', '(-2, −3)', '(3, −2)', '(-3, 2)'],
    ),
    _geoMc4(
      stem: '점 (1, 4)를 직선 y=x 에 대하여 대칭이동한 점의 좌표는?',
      correct: '(4, 1)',
      explanation: '【y=x 대칭】 (x,y)→(y,x) → (4, 1).',
      extras: _transformPointExtras(
        caption: 'y=x 대칭',
        x0: 1,
        y0: 4,
        x1: 4,
        y1: 1,
      ),
      distractors: const ['(-1, −4)', '(1, −4)', '(-4, −1)', '(4, −1)'],
    ),
    _geoMc4(
      stem: 'y = x²+1 의 그래프를 x축에 대하여 대칭이동한 식은?',
      correct: 'y=−(x²+1)',
      explanation:
          '【그래프 x축 대칭】 y=f(x) → y=−f(x)\n'
          '→ y = −(x²+1).',
      extras: _transformPointExtras(
        caption: 'y=−f(x)',
        x0: 0,
        y0: 1,
        x1: 0,
        y1: -1,
      ),
      distractors: const ['y=(−x)²+1', 'y=−x²+1', 'y=x²−1', 'x=y²+1'],
    ),
    _geoMc4(
      stem: 'y = √x 의 그래프를 y축에 대하여 대칭이동한 식은?',
      correct: 'y=√(−x)',
      explanation:
          '【그래프 y축 대칭】 y=f(x) → y=f(−x)\n'
          '→ y = √(−x)  (정의역 x≤0).',
      extras: _transformPointExtras(
        caption: 'y=f(−x)',
        x0: 1,
        y0: 1,
        x1: -1,
        y1: 1,
      ),
      distractors: const ['y=−√x', 'y=√x 그대로', 'x=√y', 'y=√(x−1)'],
    ),
    _geoMc4(
      stem: 'y = 2x−1 을 원점에 대하여 대칭이동한 식은?',
      correct: 'y=2x+1',
      explanation:
          '【원점 대칭】 y=f(x) → y=−f(−x)\n'
          'f(−x)=2(−x)−1=−2x−1\n'
          '−f(−x)=2x+1 → y=2x+1.',
      extras: _transformPointExtras(
        caption: '원점 대칭 직선',
        x0: 1,
        y0: 1,
        x1: -1,
        y1: -1,
      ),
      distractors: const ['y=−2x−1', 'y=−2x+1', 'y=2x−1', 'x=2y−1'],
    ),
    _geoMc4(
      stem: '원 (x−2)²+(y−1)²=4 를 x축에 대하여 대칭이동한 원의 방정식은?',
      correct: '(x−2)²+(y+1)²=4',
      explanation:
          '중심 (2,1) → x축 대칭 (2,−1), r=2\n'
          '(x−2)²+(y+1)²=4.',
      extras: _circleExtras(
        type: 'standard',
        caption: '원 x축 대칭',
        cx: 2,
        cy: -1,
        r: 2,
      ),
      distractors: const [
        '(x+2)²+(y−1)²=4',
        '(x−2)²+(y−1)²=4',
        '(x+2)²+(y+1)²=4',
        'x²+(y+1)²=4',
      ],
    ),
    _geoMc4(
      stem: '점 A(2, 3)를 y축 대칭 후, 이어서 x축 대칭한 점의 좌표는?',
      correct: '(-2, −3)',
      explanation:
          'y축: (2,3)→(−2,3)\n'
          'x축: (−2,3)→(−2,−3)\n'
          '(결과 = 원점 대칭과 같음).',
      extras: _transformPointExtras(
        caption: 'y축→x축 합성',
        x0: 2,
        y0: 3,
        x1: -2,
        y1: -3,
      ),
      distractors: const ['(2, −3)', '(-2, 3)', '(3, 2)', '(-3, −2)'],
    ),
    _geoMc4(
      stem: 'y=f(x)를 직선 y=x 에 대하여 대칭이동하면 얻는 것은?',
      correct: 'x=f(y) (역함수의 그래프)',
      explanation:
          'y=x 대칭은 x↔y 교환 → x=f(y)\n'
          '(역함수 y=f⁻¹(x) 와 같은 그래프).',
      extras: _transformPointExtras(
        caption: 'y=x 대칭=역함수',
        x0: 1,
        y0: 2,
        x1: 2,
        y1: 1,
      ),
      distractors: const ['y=−f(x)', 'y=f(−x)', 'y=−f(−x)', 'y=f(x) 그대로'],
    ),
    _geoMc4(
      stem: '다음 중 점 (a,b)를 원점 대칭한 결과로 옳은 것은?',
      correct: '(−a, −b)',
      explanation: '원점 대칭: 부호가 둘 다 바뀜.',
      extras: _transformPointExtras(
        caption: '(a,b)→(−a,−b)',
        x0: 2,
        y0: 1,
        x1: -2,
        y1: -1,
      ),
      distractors: const ['(a, −b)', '(−a, b)', '(b, a)', '(−b, −a)'],
    ),
    _geoMc4(
      stem: '원 x²+y²=9 를 y축에 대하여 대칭이동한 원의 방정식은?',
      correct: 'x²+y²=9',
      explanation:
          '중심 (0,0)은 y축 대칭해도 (0,0). r=3 불변\n'
          '원점 중심 원은 축 대칭에 대해 불변.',
      extras: _circleExtras(
        type: 'standard',
        caption: '원점 중심 · 불변',
        cx: 0,
        cy: 0,
        r: 3,
      ),
      distractors: const [
        '(x+0)²+(−y)²=9 만 다름',
        '−x²+y²=9',
        'x²−y²=9',
        '(x)²+(−y)²=3',
      ],
    ),
  ];

  // ═══════ H-GEO-52: 주기함수의 표현 ═══════
  // f(x+p)=f(x) (모든 x), 최소 양수 p = 기본주기
  // sin, cos: 2π / tan: π
  // sin(bx): 2π/|b|  등

  GeometryDiagramExtras _periodExtras(String caption) {
    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.coordinateDivision,
      labels: ['period', 'T', caption],
      markedSides: const ['0', '0', '1', '0', '', '', '1', '0'],
      role: GeometryDiagramRole.scaffold,
    );
  }

  List<MathProblem> _periodicFunctionPool() => [
    _geoMc4(
      stem: '함수 f가 주기 p를 가질 때 성립하는 식은? (모든 실수 x)',
      correct: 'f(x+p)=f(x)',
      explanation:
          '【정의】 0이 아닌 상수 p에 대해\n'
          '모든 x에서 f(x+p)=f(x) 이면 주기함수, p를 주기라 한다.',
      extras: _periodExtras('f(x+p)=f(x)'),
      distractors: const [
        'f(x+p)=f(x)+p',
        'f(px)=f(x)',
        'f(x+p)=−f(x)',
        'f′(x+p)=f(x)',
      ],
    ),
    _geoMc4(
      stem: 'y=sin x 의 기본주기(최소 양의 주기)는?',
      correct: '2π',
      explanation: 'sin(x+2π)=sin x 이고, 더 작은 양수 주기는 없음 → 2π.',
      extras: _periodExtras('sin 주기 2π'),
      distractors: const ['π', 'π/2', '4π', '1'],
    ),
    _geoMc4(
      stem: 'y=tan x 의 기본주기는?',
      correct: 'π',
      explanation: 'tan(x+π)=tan x. (점근선 간격도 π).',
      extras: _periodExtras('tan 주기 π'),
      distractors: const ['2π', 'π/2', '4π', 'π/4'],
    ),
    _geoMc4(
      stem: 'y=sin(2x) 의 기본주기는?',
      correct: 'π',
      explanation:
          '일반: y=sin(bx) 의 기본주기 = 2π/|b|\n'
          'b=2 → 2π/2 = π.',
      extras: _periodExtras('sin(2x) → π'),
      distractors: const ['2π', 'π/2', '4π', '1'],
    ),
    _geoMc4(
      stem: 'y=cos(x/2) 의 기본주기는?',
      correct: '4π',
      explanation: 'y=cos(bx), b=1/2 → 2π/|1/2| = 4π.',
      extras: _periodExtras('cos(x/2) → 4π'),
      distractors: const ['2π', 'π', 'π/2', '8π'],
    ),
    _geoMc4(
      stem: 'y=tan(3x) 의 기본주기는?',
      correct: 'π/3',
      explanation: 'y=tan(bx) 기본주기 = π/|b| → π/3.',
      extras: _periodExtras('tan(3x) → π/3'),
      distractors: const ['π', '2π/3', '3π', 'π/6'],
    ),
    _geoMc4(
      stem: 'y=sin x + cos x 의 기본주기는?',
      correct: '2π',
      explanation:
          'sin x, cos x 모두 주기 2π\n'
          '합도 주기 2π. (√2 sin(x+π/4) 로 써도 주기 2π).',
      extras: _periodExtras('sin+cos → 2π'),
      distractors: const ['π', 'π/2', '4π', 'π/4'],
    ),
    _geoMc4(
      stem: '다음 중 주기함수가 아닌 것은?',
      correct: 'y=x',
      explanation:
          'y=x 는 f(x+p)=x+p ≠ x (p≠0) → 주기 없음.\n'
          '상수·sin·cos·tan 은 주기함수.',
      extras: _periodExtras('비주기: y=x'),
      distractors: const ['y=sin x', 'y=cos x', 'y=5', 'y=tan x'],
    ),
    _geoMc4(
      stem: '상수함수 y=3 에 대한 설명으로 옳은 것은?',
      correct: '임의의 실수 p≠0 이 모두 주기이다',
      explanation:
          'f(x+p)=3=f(x) 이므로 모든 p≠0 이 주기.\n'
          '(기본주기는 정의하지 않거나 없다고 봄).',
      extras: _periodExtras('상수=모든 p'),
      distractors: const ['주기가 없다', '기본주기는 반드시 1', '기본주기는 2π', '홀함수이다'],
    ),
    _geoMc4(
      stem: 'y=sin²x 의 기본주기는?',
      correct: 'π',
      explanation:
          'sin²(x+π)=sin²x\n'
          '(공식: sin²x=(1−cos 2x)/2 → 주기 π).',
      extras: _periodExtras('sin²x → π'),
      distractors: const ['2π', 'π/2', '4π', 'π/4'],
    ),
    _geoMc4(
      stem: 'f(x)=sin x 일 때 f(x+4π) 와 f(x)의 관계는?',
      correct: '항상 같다',
      explanation:
          '4π = 2·(2π) 이므로 두 번 주기 이동\n'
          'f(x+4π)=sin(x+4π)=sin x = f(x).',
      extras: _periodExtras('f(x+4π)=f(x)'),
      distractors: const [
        '항상 부호가 반대',
        'x>0 일 때만 같다',
        '성립하지 않는다',
        'f(x)+1 과 같다',
      ],
    ),
    _geoMc4(
      stem: 'y=cos(2x−π/3) 의 기본주기는?',
      correct: 'π',
      explanation:
          '위상 이동(−π/3)은 주기를 바꾸지 않음\n'
          'y=cos(2x) 와 같이 2π/2 = π.',
      extras: _periodExtras('위상 불변 주기'),
      distractors: const ['2π', 'π/2', 'π/3', '4π'],
    ),
    _geoMc4(
      stem: '최소 양의 주기 p에 대해 f(x+2p)=f(x) 가 성립할 때, 2p 는?',
      correct: '주기이다 (기본주기일 필요는 없음)',
      explanation:
          '기본주기 p이면 2p, 3p, … 모두 주기\n'
          '2p 는 주기이지만 최소(기본)는 아님.',
      extras: _periodExtras('np 도 주기'),
      distractors: const ['반드시 기본주기이다', '주기가 아니다', '항상 0이다', '음수이다'],
    ),
    _geoMc4(
      stem: 'y=sin(4x)+sin(2x) 의 기본주기는?',
      correct: 'π',
      explanation:
          'sin(4x) 주기 π/2, sin(2x) 주기 π\n'
          '합의 기본주기 = 각 주기의 최소공배수 격 → π.',
      extras: _periodExtras('합의 주기 LCM'),
      distractors: const ['π/2', '2π', 'π/4', '4π'],
    ),
  ];

  // ═══════ H-GEO-06~11: sin 그래프 변환 (그래프→식) ═══════

  /// markedSides: [trigsin|trigcos, a, b, pPi, q]  p = pPi·π
  GeometryDiagramExtras _sinGraphExtras({
    required double a,
    required double b,
    required double pPi,
    required double q,
    required String formula,
    String caption = '',
    bool cos = false,
  }) {
    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.trigSinGraph,
      role: GeometryDiagramRole.essential,
      labels: caption.isEmpty ? [formula] : [formula, caption],
      markedSides: [
        cos ? 'trigcos' : 'trigsin',
        _rawNum(a),
        _rawNum(b),
        _rawNum(pPi),
        _rawNum(q),
      ],
    );
  }

  GeometryDiagramExtras _cosGraphExtras({
    required double a,
    required double b,
    required double pPi,
    required double q,
    required String formula,
    String caption = '',
  }) => _sinGraphExtras(
    a: a,
    b: b,
    pPi: pPi,
    q: q,
    formula: formula,
    caption: caption,
    cos: true,
  );

  /// 그래프 렌더러(markedSides)용 숫자 — 반드시 double.tryParse 가능한 소수 문자열.
  String _rawNum(double v) {
    if ((v - v.roundToDouble()).abs() < 1e-9) return '${v.round()}';
    final s = v.toStringAsFixed(6);
    return s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }

  /// 기약분수 (분자, 분모) — 분모 2~12에서 찾지 못하면 null.
  (int, int)? _fracParts(double v) {
    for (var d = 2; d <= 12; d++) {
      final n = (v * d).round();
      if ((v - n / d).abs() < 1e-9) {
        var a = n.abs(), b = d;
        while (b != 0) {
          final t = a % b;
          a = b;
          b = t;
        }
        return (n ~/ a, d ~/ a);
      }
    }
    return null;
  }

  /// 화면 표시용 숫자. 분수는 `n/d` 로 두면 MathExpressionDisplay 가 세로 분수로 그린다.
  /// (1/2 같은 유니코드 글리프는 렌더러가 쌓지 않으므로 쓰지 않는다.)
  String _numStr(double v) {
    if ((v - v.roundToDouble()).abs() < 1e-9) return '${v.round()}';
    final f = _fracParts(v);
    if (f != null) {
      final (n, d) = f;
      return '$n/$d';
    }
    return _rawNum(v);
  }

  /// `fn(bx)` 의 괄호 안. b 가 분수면 x/2, 3x/2 꼴 (1/2x 는 분모가 2x 로 읽힘).
  String _bxInner(double b) {
    final f = (b - b.roundToDouble()).abs() < 1e-9 ? null : _fracParts(b);
    if (f == null) return '${_numStr(b)}x';
    final (n, d) = f;
    final sign = n < 0 ? '-' : '';
    final m = n.abs();
    return '$sign${m == 1 ? '' : m}x/$d';
  }

  String _fmtTrigExpr({
    required String fn, // 'sin' | 'cos'
    double a = 1,
    double b = 1,
    double pPi = 0,
    double q = 0,
  }) {
    final pAbs = _fmtPPi(pPi.abs());
    String body;
    if (b == 1 && pPi.abs() < 1e-12) {
      body = '$fn x';
    } else if (b == 1) {
      body = pPi >= 0 ? '$fn(x−$pAbs)' : '$fn(x+$pAbs)';
    } else if (pPi.abs() < 1e-12) {
      body = '$fn(${_bxInner(b)})';
    } else {
      final bLab = _numStr(b);
      final inner = pPi >= 0 ? 'x−$pAbs' : 'x+$pAbs';
      body = '$fn $bLab($inner)';
    }
    var expr = body;
    if ((a - 1).abs() > 1e-12 && (a + 1).abs() > 1e-12) {
      expr = '${_numStr(a)} $body';
    } else if ((a + 1).abs() < 1e-12) {
      expr = '−$body';
    }
    if (q > 1e-12) {
      expr = '$expr + ${_numStr(q)}';
    } else if (q < -1e-12) {
      expr = '$expr − ${_numStr(-q)}';
    }
    return 'y = $expr';
  }

  String _fmtSinExpr({
    double a = 1,
    double b = 1,
    double pPi = 0,
    double q = 0,
  }) => _fmtTrigExpr(fn: 'sin', a: a, b: b, pPi: pPi, q: q);

  String _fmtCosExpr({
    double a = 1,
    double b = 1,
    double pPi = 0,
    double q = 0,
  }) => _fmtTrigExpr(fn: 'cos', a: a, b: b, pPi: pPi, q: q);

  String _fmtPPi(double pPi) {
    if (pPi == 0) return '0';
    final abs = pPi.abs();
    if ((abs - 1).abs() < 1e-9) return 'π';
    if ((abs - 0.5).abs() < 1e-9) return 'π/2';
    if ((abs - 1 / 3).abs() < 1e-9) return 'π/3';
    if ((abs - 0.25).abs() < 1e-9) return 'π/4';
    if ((abs - 1 / 6).abs() < 1e-9) return 'π/6';
    if ((abs - 2 / 3).abs() < 1e-9) return '2π/3';
    final f = _fracParts(abs);
    if (f != null) {
      final (n, d) = f;
      if (d == 1) return '${n == 1 ? '' : n}π';
      return '${n == 1 ? '' : n}π/$d';
    }
    return '${_numStr(abs)}π';
  }

  MathProblem _sinGraphMc({
    required String stem,
    required String correct,
    required List<String> distractors,
    required String explanation,
    required GeometryDiagramExtras extras,
  }) {
    return _geoMc4(
      stem: stem,
      correct: correct,
      explanation: explanation,
      extras: extras,
      distractors: distractors,
    );
  }

  List<MathProblem> _sinGraphBasePool() {
    final base = _fmtSinExpr();
    final e = _sinGraphExtras(
      a: 1,
      b: 1,
      pPi: 0,
      q: 0,
      formula: base,
      caption: '주기 2π · 진폭 1 · 원점 통과',
    );
    return [
      _sinGraphMc(
        stem:
            '아래 그래프(기본 사인파)에 해당하는 식은?\n'
            '(주기 2π, 최댓값 1, 최솟값 −1, 원점 통과)',
        correct: 'y = sin x',
        distractors: const [
          'y = 2 sin x',
          'y = sin(2x)',
          'y = sin x + 1',
          'y = cos x',
        ],
        explanation:
            '【기본 sin x】\n'
            '진폭 1, 주기 2π, (0,0) 통과 → y=sin x.',
        extras: e,
      ),
      _sinGraphMc(
        stem: 'y=sin x 의 기본주기(최소 양의 주기)는?',
        correct: '2π',
        distractors: const ['π', '4π', 'π/2', '1'],
        explanation:
            '【기본 주기】\n'
            'sin(x+2π)=sin x 이고 더 작은 양수 주기는 없음.',
        extras: e,
      ),
      _sinGraphMc(
        stem: 'y=sin x 의 최댓값·최솟값은?',
        correct: '1 과 −1',
        distractors: const ['2 와 −2', '0 과 1', 'π 와 −π', '1 과 0'],
        explanation:
            '【치역】\n'
            'sin x 의 치역은 [−1, 1]이야.',
        extras: e,
      ),
      _sinGraphMc(
        stem: '아래 그래프가 y=sin x 일 때, x=π/2 에서의 함숫값은?',
        correct: '1',
        distractors: const ['0', '−1', '1/2', '√2/2'],
        explanation:
            '【특수값】\n'
            'sin(π/2)=1 이 최댓값(최대점).',
        extras: e,
      ),
      _sinGraphMc(
        stem: 'y=sin x 그래프가 원점을 지나는 이유로 알맞은 것은?',
        correct: 'sin 0 = 0',
        distractors: const [
          '주기가 2π 이므로',
          '최댓값이 1 이므로',
          '항상 양수이므로',
          'cos 0 = 0',
        ],
        explanation:
            '【원점】\n'
            'sin 0=0 이므로 점 (0,0)을 지나.',
        extras: e,
      ),
      _sinGraphMc(
        stem: '아래 그래프와 일치하지 않는 설명은?',
        correct: '주기가 π 이다',
        distractors: const ['진폭이 1 이다', '최댓값이 1 이다', 'x=π 에서 y=0', '원점을 지난다'],
        explanation:
            '【함정】\n'
            'y=sin x 의 기본주기는 2π야 (π 아님).',
        extras: e,
      ),
    ];
  }

  List<MathProblem> _sinGraphAmpPool() {
    final items = <MathProblem>[];
    for (final a in [2.0, 3.0, 0.5]) {
      final correct = _fmtSinExpr(a: a);
      final extras = _sinGraphExtras(
        a: a,
        b: 1,
        pPi: 0,
        q: 0,
        formula: correct,
        caption: '진폭 |a|=${_numStr(a)} · 주기 2π',
      );
      items.add(
        _sinGraphMc(
          stem:
              '아래 그래프에 해당하는 식은?\n'
              '(최댓값 ${_numStr(a)}, 최솟값 −${_numStr(a)}, 주기 2π)',
          correct: correct,
          distractors: [
            _fmtSinExpr(a: a == 2 ? 3 : 2),
            _fmtSinExpr(b: a == 0.5 ? 2 : a.roundToDouble()),
            _fmtSinExpr(q: a == 0.5 ? 1 : a.roundToDouble()),
            'y = sin x',
          ],
          explanation:
              '【a sin x · 진폭】\n'
              '위아래 높이만 |a| 배로 늘어남. 주기는 그대로 2π.\n'
              '최댓값 |a|, 최솟값 −|a| → $correct',
          extras: extras,
        ),
      );
    }
    items.add(
      _sinGraphMc(
        stem: 'y=2 sin x 와 y=sin x 를 비교할 때 달라지는 것은?',
        correct: '진폭(최댓값·최솟값)',
        distractors: const ['주기', '영점의 x좌표', '원점 통과 여부', '정의역'],
        explanation: 'a 는 진폭만 바꿈. 영점·주기는 동일.',
        extras: _sinGraphExtras(
          a: 2,
          b: 1,
          pPi: 0,
          q: 0,
          formula: 'y = 2 sin x',
          caption: '진폭 2',
        ),
      ),
    );
    items.add(
      _sinGraphMc(
        stem: '아래 그래프(진폭 3)에 해당하는 식은?',
        correct: 'y = 3 sin x',
        distractors: const [
          'y = sin(3x)',
          'y = sin x + 3',
          'y = 3 sin(3x)',
          'y = sin x',
        ],
        explanation:
            '【진폭 3】\n'
            '최대 3·최소 −3·주기 2π → a=3, b=1, p=q=0.',
        extras: _sinGraphExtras(
          a: 3,
          b: 1,
          pPi: 0,
          q: 0,
          formula: 'y = 3 sin x',
          caption: '진폭 3',
        ),
      ),
    );
    return items;
  }

  List<MathProblem> _sinGraphPeriodPool() {
    final items = <MathProblem>[];
    for (final b in [2.0, 3.0, 0.5]) {
      final correct = _fmtSinExpr(b: b);
      final period = b == 0.5 ? '4π' : (b == 2 ? 'π' : '2π/3');
      final extras = _sinGraphExtras(
        a: 1,
        b: b,
        pPi: 0,
        q: 0,
        formula: correct,
        caption: '주기 $period · 진폭 1',
      );
      items.add(
        _sinGraphMc(
          stem:
              '아래 그래프에 해당하는 식은?\n'
              '(진폭 1, 기본주기 $period)',
          correct: correct,
          distractors: [
            _fmtSinExpr(a: b == 0.5 ? 2 : b.roundToDouble()),
            _fmtSinExpr(b: b == 2 ? 3 : 2),
            _fmtSinExpr(q: 1),
            'y = sin x',
          ],
          explanation:
              '【sin(ax) · 주기】\n'
              '주기 T = 2π/|a| = $period.\n'
              '진폭은 1 그대로 → $correct',
          extras: extras,
        ),
      );
    }
    items.add(
      _sinGraphMc(
        stem: 'y=sin(2x) 의 기본주기는?',
        correct: 'π',
        distractors: const ['2π', 'π/2', '4π', '2'],
        explanation: 'T = 2π/|2| = π.',
        extras: _sinGraphExtras(
          a: 1,
          b: 2,
          pPi: 0,
          q: 0,
          formula: 'y = sin(2x)',
          caption: '주기 π',
        ),
      ),
    );
    items.add(
      _sinGraphMc(
        stem: '아래처럼 같은 구간에서 더 빨리 진동하는 그래프의 식은?',
        correct: 'y = sin(3x)',
        distractors: const [
          'y = 3 sin x',
          'y = sin x + 3',
          'y = sin(x/3)',
          'y = sin x',
        ],
        explanation:
            '【주기 단축】\n'
            'a=3 → 주기 2π/3 로 더 조밀. 진폭 변화(3 sin x)와 혼동 주의.',
        extras: _sinGraphExtras(
          a: 1,
          b: 3,
          pPi: 0,
          q: 0,
          formula: 'y = sin(3x)',
          caption: '주기 2π/3',
        ),
      ),
    );
    return items;
  }

  List<MathProblem> _sinGraphPhasePool() {
    final configs = <(double, String)>[
      (0.5, 'π/2'),
      (1 / 3, 'π/3'),
      (0.25, 'π/4'),
      (1 / 6, 'π/6'),
    ];
    final items = <MathProblem>[];
    for (final (pPi, pLab) in configs) {
      final correct = _fmtSinExpr(pPi: pPi);
      final extras = _sinGraphExtras(
        a: 1,
        b: 1,
        pPi: pPi,
        q: 0,
        formula: correct,
        caption: '오른쪽 $pLab 이동 · 진폭 1 · 주기 2π',
      );
      items.add(
        _sinGraphMc(
          stem:
              '아래 그래프에 해당하는 식은?\n'
              '(y=sin x 를 오른쪽으로 $pLab 이동, 진폭·주기 동일)',
          correct: correct,
          distractors: [
            _fmtSinExpr(pPi: -pPi),
            _fmtSinExpr(q: 1),
            _fmtSinExpr(b: 2),
            'y = sin x',
          ],
          explanation:
              '【sin(x−p) · 좌우 이동】\n'
              'x−p → 그래프를 오른쪽으로 p 만큼.\n'
              'p=$pLab → $correct',
          extras: extras,
        ),
      );
    }
    items.add(
      _sinGraphMc(
        stem: 'y=sin(x−π/2) 는 y=sin x 를?',
        correct: '오른쪽으로 π/2 이동',
        distractors: const [
          '왼쪽으로 π/2 이동',
          '위로 π/2 이동',
          '아래로 π/2 이동',
          '주기만 반으로',
        ],
        explanation: 'x−p (p>0) → 오른쪽 p.',
        extras: _sinGraphExtras(
          a: 1,
          b: 1,
          pPi: 0.5,
          q: 0,
          formula: 'y = sin(x−π/2)',
          caption: '위상 이동',
        ),
      ),
    );
    return items;
  }

  List<MathProblem> _sinGraphVertPool() {
    final items = <MathProblem>[];
    for (final q in [1.0, 2.0, -1.0]) {
      final correct = _fmtSinExpr(q: q);
      final maxV = 1 + q;
      final minV = -1 + q;
      final extras = _sinGraphExtras(
        a: 1,
        b: 1,
        pPi: 0,
        q: q,
        formula: correct,
        caption:
            '기준선 y=${_numStr(q)} · 최대 ${_numStr(maxV)} · 최소 ${_numStr(minV)}',
      );
      final dir = q > 0 ? '위' : '아래';
      items.add(
        _sinGraphMc(
          stem:
              '아래 그래프에 해당하는 식은?\n'
              '(y=sin x 를 ${dir}로 ${_numStr(q.abs())} 이동)',
          correct: correct,
          distractors: [
            _fmtSinExpr(a: q.abs() == 1 ? 2 : q.abs()),
            _fmtSinExpr(q: -q),
            _fmtSinExpr(pPi: 0.5),
            'y = sin x',
          ],
          explanation:
              '【sin x + q · 상하 이동】\n'
              '전체가 y 방향으로 q 이동. 주기·모양 유지.\n'
              '최댓값 1+q, 최솟값 −1+q → $correct',
          extras: extras,
        ),
      );
    }
    items.add(
      _sinGraphMc(
        stem: 'y=sin x + 2 의 최댓값은?',
        correct: '3',
        distractors: const ['2', '1', '0', '4'],
        explanation: '1 + 2 = 3. 기준선 y=2 위로 진폭 1.',
        extras: _sinGraphExtras(
          a: 1,
          b: 1,
          pPi: 0,
          q: 2,
          formula: 'y = sin x + 2',
          caption: '상하 +2',
        ),
      ),
    );
    return items;
  }

  List<MathProblem> _sinGraphFullPool() {
    final specs = <({double a, double b, double pPi, double q})>[
      (a: 2, b: 2, pPi: 0, q: 0), // a sin(bx)
      (a: 2, b: 1, pPi: 0.5, q: 0),
      (a: 1, b: 2, pPi: 1 / 6, q: 1),
      (a: 2, b: 2, pPi: 0.25, q: 1),
      (a: 3, b: 1, pPi: 0, q: -1),
      (a: 2, b: 3, pPi: 0, q: 0),
    ];
    final items = <MathProblem>[];
    for (final s in specs) {
      final correct = _fmtSinExpr(a: s.a, b: s.b, pPi: s.pPi, q: s.q);
      final period = s.b == 1
          ? '2π'
          : (s.b == 2 ? 'π' : (s.b == 3 ? '2π/3' : '2π/${_numStr(s.b)}'));
      final extras = _sinGraphExtras(
        a: s.a,
        b: s.b,
        pPi: s.pPi,
        q: s.q,
        formula: correct,
        caption:
            '진폭 ${_numStr(s.a.abs())} · 주기 $period · '
            'q=${_numStr(s.q)}',
      );
      // distractors: swap a/b, wrong p, wrong q
      final d1 = _fmtSinExpr(
        a: s.b == 1 ? s.a + 1 : s.b,
        b: s.a == s.b ? 1 : s.a,
        pPi: s.pPi,
        q: s.q,
      );
      final d2 = _fmtSinExpr(a: s.a, b: s.b, pPi: s.pPi == 0 ? 0.5 : 0, q: s.q);
      final d3 = _fmtSinExpr(a: s.a, b: s.b, pPi: s.pPi, q: s.q == 0 ? 1 : 0);
      final d4 = _fmtSinExpr(a: 1, b: 1, pPi: 0, q: 0);
      items.add(
        _sinGraphMc(
          stem:
              '아래 그래프에 해당하는 식은?\n'
              '(진폭 ${_numStr(s.a.abs())}, 주기 $period'
              '${s.q != 0 ? ', 기준 y=${_numStr(s.q)}' : ''}'
              '${s.pPi != 0 ? ', 위상 이동 있음' : ''})',
          correct: correct,
          distractors: [d1, d2, d3, d4],
          explanation:
              '【a sin b(x−p)+q】\n'
              '· |a|=진폭 → ${_numStr(s.a)}\n'
              '· 주기 2π/|b| → $period (b=${_numStr(s.b)})\n'
              '· p → 좌우, q → 상하\n'
              '답: $correct',
          extras: extras,
        ),
      );
    }
    items.add(
      _sinGraphMc(
        stem: 'y=2 sin(2x) 에 대한 설명으로 옳은 것은?',
        correct: '진폭 2, 주기 π',
        distractors: const [
          '진폭 2, 주기 2π',
          '진폭 1, 주기 π',
          '진폭 2, 주기 2π/2=2π',
          '진폭 4, 주기 π',
        ],
        explanation: 'a=2 → 진폭 2, b=2 → T=2π/2=π.',
        extras: _sinGraphExtras(
          a: 2,
          b: 2,
          pPi: 0,
          q: 0,
          formula: 'y = 2 sin(2x)',
          caption: 'a·b 동시',
        ),
      ),
    );
    items.add(
      _sinGraphMc(
        stem: '표준형 y=a sin b(x−p)+q 에서 주기를 결정하는 문자는?',
        correct: 'b',
        distractors: const ['a', 'p', 'q', 'a와 q'],
        explanation: '주기 T=2π/|b|. a=진폭, p=좌우, q=상하.',
        extras: _sinGraphExtras(
          a: 2,
          b: 3,
          pPi: 1 / 6,
          q: 1,
          formula: 'y = 2 sin 3(x−π/6)+1',
          caption: '종합형',
        ),
      ),
    );
    return items;
  }

  // ═══════ H-GEO-12~17: cos 그래프 변환 (그래프→식) ═══════

  List<MathProblem> _cosGraphBasePool() {
    final base = _fmtCosExpr();
    final e = _cosGraphExtras(
      a: 1,
      b: 1,
      pPi: 0,
      q: 0,
      formula: base,
      caption: '주기 2π · 진폭 1 · (0,1) 통과',
    );
    return [
      _sinGraphMc(
        stem:
            '아래 그래프(기본 코사인파)에 해당하는 식은?\n'
            '(주기 2π, 최댓값 1, 최솟값 −1, x=0 에서 최댓값)',
        correct: 'y = cos x',
        distractors: const [
          'y = 2 cos x',
          'y = cos(2x)',
          'y = cos x + 1',
          'y = sin x',
        ],
        explanation:
            '【기본 cos x】\n'
            '진폭 1, 주기 2π, cos 0=1 → y축에서 최대.\n'
            'sin x 와 위상 π/2 차이.',
        extras: e,
      ),
      _sinGraphMc(
        stem: 'y=cos x 의 기본주기(최소 양의 주기)는?',
        correct: '2π',
        distractors: const ['π', '4π', 'π/2', '1'],
        explanation:
            '【기본 주기】\n'
            'cos(x+2π)=cos x 이고 더 작은 양수 주기는 없음.',
        extras: e,
      ),
      _sinGraphMc(
        stem: 'y=cos x 의 최댓값·최솟값은?',
        correct: '1 과 −1',
        distractors: const ['2 와 −2', '0 과 1', 'π 와 −π', '1 과 0'],
        explanation:
            '【치역】\n'
            'cos x 의 치역도 [−1, 1]이야.',
        extras: e,
      ),
      _sinGraphMc(
        stem: '아래 그래프가 y=cos x 일 때, x=0 에서의 함숫값은?',
        correct: '1',
        distractors: const ['0', '−1', '1/2', '√2/2'],
        explanation:
            '【특수값】\n'
            'cos 0 = 1 (y축에서 최댓값).',
        extras: e,
      ),
      _sinGraphMc(
        stem: 'y=cos x 와 y=sin x 의 관계로 옳은 것은?',
        correct: 'cos x = sin(x + π/2)',
        distractors: const [
          '그래프가 완전히 같다',
          '주기가 서로 다르다',
          '치역이 다르다',
          'cos x = sin(x − π)',
        ],
        explanation:
            '【위상】\n'
            'cos x = sin(x+π/2). 같은 모양, 좌우로 π/2 차이.',
        extras: e,
      ),
      _sinGraphMc(
        stem: '아래 그래프와 일치하지 않는 설명은?',
        correct: '원점 (0,0) 을 지난다',
        distractors: const [
          '진폭이 1 이다',
          '주기가 2π 이다',
          'x=0 에서 y=1',
          '최솟값이 −1 이다',
        ],
        explanation:
            '【sin과 차이】\n'
            'cos 0=1 이므로 (0,1) 통과. 원점 (0,0) 은 지나지 않음.',
        extras: e,
      ),
    ];
  }

  List<MathProblem> _cosGraphAmpPool() {
    final items = <MathProblem>[];
    for (final a in [2.0, 3.0, 0.5]) {
      final correct = _fmtCosExpr(a: a);
      final extras = _cosGraphExtras(
        a: a,
        b: 1,
        pPi: 0,
        q: 0,
        formula: correct,
        caption: '진폭 |a|=${_numStr(a)} · 주기 2π',
      );
      items.add(
        _sinGraphMc(
          stem:
              '아래 그래프에 해당하는 식은?\n'
              '(최댓값 ${_numStr(a)}, 최솟값 −${_numStr(a)}, 주기 2π, x=0 근처 최대)',
          correct: correct,
          distractors: [
            _fmtCosExpr(a: a == 2 ? 3 : 2),
            _fmtCosExpr(b: a == 0.5 ? 2 : a.roundToDouble()),
            _fmtCosExpr(q: a == 0.5 ? 1 : a.roundToDouble()),
            'y = cos x',
          ],
          explanation:
              '【a cos x · 진폭】\n'
              '위아래 높이만 |a| 배. 주기 2π, 최대 위치(위상) 유지.\n'
              '→ $correct',
          extras: extras,
        ),
      );
    }
    items.add(
      _sinGraphMc(
        stem: 'y=2 cos x 와 y=cos x 를 비교할 때 달라지는 것은?',
        correct: '진폭(최댓값·최솟값)',
        distractors: const ['주기', 'x=0 에서 최대 여부', '정의역', '기본주기 공식'],
        explanation: 'a 는 진폭만 바꿈. 주기·위상 형태는 동일.',
        extras: _cosGraphExtras(
          a: 2,
          b: 1,
          pPi: 0,
          q: 0,
          formula: 'y = 2 cos x',
          caption: '진폭 2',
        ),
      ),
    );
    items.add(
      _sinGraphMc(
        stem: '아래 그래프(진폭 3, cos 형)에 해당하는 식은?',
        correct: 'y = 3 cos x',
        distractors: const [
          'y = cos(3x)',
          'y = cos x + 3',
          'y = 3 cos(3x)',
          'y = 3 sin x',
        ],
        explanation:
            '【진폭 3】\n'
            '최대 3·최소 −3·주기 2π·x=0 최대 → a=3 cos.',
        extras: _cosGraphExtras(
          a: 3,
          b: 1,
          pPi: 0,
          q: 0,
          formula: 'y = 3 cos x',
          caption: '진폭 3',
        ),
      ),
    );
    return items;
  }

  List<MathProblem> _cosGraphPeriodPool() {
    final items = <MathProblem>[];
    for (final b in [2.0, 3.0, 0.5]) {
      final correct = _fmtCosExpr(b: b);
      final period = b == 0.5 ? '4π' : (b == 2 ? 'π' : '2π/3');
      final extras = _cosGraphExtras(
        a: 1,
        b: b,
        pPi: 0,
        q: 0,
        formula: correct,
        caption: '주기 $period · 진폭 1',
      );
      items.add(
        _sinGraphMc(
          stem:
              '아래 그래프에 해당하는 식은?\n'
              '(진폭 1, 기본주기 $period, cos 형)',
          correct: correct,
          distractors: [
            _fmtCosExpr(a: b == 0.5 ? 2 : b.roundToDouble()),
            _fmtCosExpr(b: b == 2 ? 3 : 2),
            _fmtCosExpr(q: 1),
            'y = cos x',
          ],
          explanation:
              '【cos(ax) · 주기】\n'
              'T = 2π/|a| = $period. 진폭 1.\n'
              '→ $correct',
          extras: extras,
        ),
      );
    }
    items.add(
      _sinGraphMc(
        stem: 'y=cos(2x) 의 기본주기는?',
        correct: 'π',
        distractors: const ['2π', 'π/2', '4π', '2'],
        explanation:
            '【주기】\n'
            'T = 2π/|2| = π. (sin 과 동일 규칙)',
        extras: _cosGraphExtras(
          a: 1,
          b: 2,
          pPi: 0,
          q: 0,
          formula: 'y = cos(2x)',
          caption: '주기 π',
        ),
      ),
    );
    items.add(
      _sinGraphMc(
        stem: '아래처럼 같은 구간에서 더 빨리 진동하는 cos 그래프의 식은?',
        correct: 'y = cos(3x)',
        distractors: const [
          'y = 3 cos x',
          'y = cos x + 3',
          'y = cos(x/3)',
          'y = cos x',
        ],
        explanation:
            '【주기 단축】\n'
            'a=3 → 주기 2π/3. 진폭 변화(3 cos x)와 혼동 주의.',
        extras: _cosGraphExtras(
          a: 1,
          b: 3,
          pPi: 0,
          q: 0,
          formula: 'y = cos(3x)',
          caption: '주기 2π/3',
        ),
      ),
    );
    return items;
  }

  List<MathProblem> _cosGraphPhasePool() {
    final configs = <(double, String)>[
      (0.5, 'π/2'),
      (1 / 3, 'π/3'),
      (0.25, 'π/4'),
      (1 / 6, 'π/6'),
    ];
    final items = <MathProblem>[];
    for (final (pPi, pLab) in configs) {
      final correct = _fmtCosExpr(pPi: pPi);
      final extras = _cosGraphExtras(
        a: 1,
        b: 1,
        pPi: pPi,
        q: 0,
        formula: correct,
        caption: '오른쪽 $pLab 이동 · 진폭 1 · 주기 2π',
      );
      items.add(
        _sinGraphMc(
          stem:
              '아래 그래프에 해당하는 식은?\n'
              '(y=cos x 를 오른쪽으로 $pLab 이동, 진폭·주기 동일)',
          correct: correct,
          distractors: [
            _fmtCosExpr(pPi: -pPi),
            _fmtCosExpr(q: 1),
            _fmtCosExpr(b: 2),
            'y = cos x',
          ],
          explanation:
              '【cos(x−p) · 좌우 이동】\n'
              'x−p → 오른쪽 p. p=$pLab → $correct',
          extras: extras,
        ),
      );
    }
    items.add(
      _sinGraphMc(
        stem: 'y=cos(x−π/2) 는 y=cos x 를?',
        correct: '오른쪽으로 π/2 이동',
        distractors: const [
          '왼쪽으로 π/2 이동',
          '위로 π/2 이동',
          '아래로 π/2 이동',
          '주기만 반으로',
        ],
        explanation:
            '【위상】\n'
            'x−p (p>0) → 오른쪽 p. (참고: cos(x−π/2)=sin x)',
        extras: _cosGraphExtras(
          a: 1,
          b: 1,
          pPi: 0.5,
          q: 0,
          formula: 'y = cos(x−π/2)',
          caption: '위상 이동',
        ),
      ),
    );
    return items;
  }

  List<MathProblem> _cosGraphVertPool() {
    final items = <MathProblem>[];
    for (final q in [1.0, 2.0, -1.0]) {
      final correct = _fmtCosExpr(q: q);
      final maxV = 1 + q;
      final minV = -1 + q;
      final extras = _cosGraphExtras(
        a: 1,
        b: 1,
        pPi: 0,
        q: q,
        formula: correct,
        caption:
            '기준선 y=${_numStr(q)} · 최대 ${_numStr(maxV)} · 최소 ${_numStr(minV)}',
      );
      final dir = q > 0 ? '위' : '아래';
      items.add(
        _sinGraphMc(
          stem:
              '아래 그래프에 해당하는 식은?\n'
              '(y=cos x 를 ${dir}로 ${_numStr(q.abs())} 이동)',
          correct: correct,
          distractors: [
            _fmtCosExpr(a: q.abs() == 1 ? 2 : q.abs()),
            _fmtCosExpr(q: -q),
            _fmtCosExpr(pPi: 0.5),
            'y = cos x',
          ],
          explanation:
              '【cos x + q · 상하 이동】\n'
              '중심선 y=q. 최댓값 1+q, 최솟값 −1+q.\n'
              '→ $correct',
          extras: extras,
        ),
      );
    }
    items.add(
      _sinGraphMc(
        stem: 'y=cos x + 2 의 최댓값은?',
        correct: '3',
        distractors: const ['2', '1', '0', '4'],
        explanation:
            '【상하】\n'
            '1 + 2 = 3. 기준선 y=2 위로 진폭 1.',
        extras: _cosGraphExtras(
          a: 1,
          b: 1,
          pPi: 0,
          q: 2,
          formula: 'y = cos x + 2',
          caption: '상하 +2',
        ),
      ),
    );
    return items;
  }

  List<MathProblem> _cosGraphFullPool() {
    final specs = <({double a, double b, double pPi, double q})>[
      (a: 2, b: 2, pPi: 0, q: 0),
      (a: 2, b: 1, pPi: 0.5, q: 0),
      (a: 1, b: 2, pPi: 1 / 6, q: 1),
      (a: 2, b: 2, pPi: 0.25, q: 1),
      (a: 3, b: 1, pPi: 0, q: -1),
      (a: 2, b: 3, pPi: 0, q: 0),
    ];
    final items = <MathProblem>[];
    for (final s in specs) {
      final correct = _fmtCosExpr(a: s.a, b: s.b, pPi: s.pPi, q: s.q);
      final period = s.b == 1
          ? '2π'
          : (s.b == 2 ? 'π' : (s.b == 3 ? '2π/3' : '2π/${_numStr(s.b)}'));
      final extras = _cosGraphExtras(
        a: s.a,
        b: s.b,
        pPi: s.pPi,
        q: s.q,
        formula: correct,
        caption: '진폭 ${_numStr(s.a.abs())} · 주기 $period · q=${_numStr(s.q)}',
      );
      final d1 = _fmtCosExpr(
        a: s.b == 1 ? s.a + 1 : s.b,
        b: s.a == s.b ? 1 : s.a,
        pPi: s.pPi,
        q: s.q,
      );
      final d2 = _fmtCosExpr(a: s.a, b: s.b, pPi: s.pPi == 0 ? 0.5 : 0, q: s.q);
      final d3 = _fmtCosExpr(a: s.a, b: s.b, pPi: s.pPi, q: s.q == 0 ? 1 : 0);
      items.add(
        _sinGraphMc(
          stem:
              '아래 그래프에 해당하는 식은?\n'
              '(진폭 ${_numStr(s.a.abs())}, 주기 $period'
              '${s.q != 0 ? ', 기준 y=${_numStr(s.q)}' : ''}'
              '${s.pPi != 0 ? ', 위상 이동 있음' : ''}, cos 형)',
          correct: correct,
          distractors: [d1, d2, d3, 'y = cos x'],
          explanation:
              '【a cos b(x−p)+q】\n'
              '· |a|=진폭 → ${_numStr(s.a)}\n'
              '· 주기 2π/|b| → $period\n'
              '· p 좌우, q 상하\n'
              '답: $correct',
          extras: extras,
        ),
      );
    }
    items.add(
      _sinGraphMc(
        stem: 'y=2 cos(2x) 에 대한 설명으로 옳은 것은?',
        correct: '진폭 2, 주기 π',
        distractors: const [
          '진폭 2, 주기 2π',
          '진폭 1, 주기 π',
          '진폭 2, 주기 4π',
          '진폭 4, 주기 π',
        ],
        explanation:
            '【a·b】\n'
            'a=2 → 진폭 2, b=2 → T=2π/2=π.',
        extras: _cosGraphExtras(
          a: 2,
          b: 2,
          pPi: 0,
          q: 0,
          formula: 'y = 2 cos(2x)',
          caption: 'a·b 동시',
        ),
      ),
    );
    items.add(
      _sinGraphMc(
        stem: '표준형 y=a cos b(x−p)+q 에서 주기를 결정하는 문자는?',
        correct: 'b',
        distractors: const ['a', 'p', 'q', 'a와 q'],
        explanation:
            '【정리】\n'
            '주기 T=2π/|b|. a=진폭, p=좌우, q=상하. (sin 과 동일)',
        extras: _cosGraphExtras(
          a: 2,
          b: 3,
          pPi: 1 / 6,
          q: 1,
          formula: 'y = 2 cos 3(x−π/6)+1',
          caption: '종합형',
        ),
      ),
    );
    return items;
  }

  // ═══════ H-GEO-18~21: tan 그래프 변환 ═══════

  GeometryDiagramExtras _tanGraphExtras({
    required double a,
    required double b,
    required double pPi,
    required double q,
    required String formula,
    String caption = '',
  }) {
    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.trigSinGraph,
      role: GeometryDiagramRole.essential,
      labels: caption.isEmpty ? [formula] : [formula, caption],
      markedSides: [
        'trigtan',
        _rawNum(a),
        _rawNum(b),
        _rawNum(pPi),
        _rawNum(q),
      ],
    );
  }

  String _fmtTanExpr({
    double a = 1,
    double b = 1,
    double pPi = 0,
    double q = 0,
  }) {
    final pAbs = _fmtPPi(pPi.abs());
    final body = b == 1 && pPi.abs() < 1e-12
        ? 'tan x'
        : b == 1
        ? (pPi >= 0 ? 'tan(x−$pAbs)' : 'tan(x+$pAbs)')
        : pPi.abs() < 1e-12
        ? 'tan(${_bxInner(b)})'
        : 'tan ${_numStr(b)}(${pPi >= 0 ? 'x−$pAbs' : 'x+$pAbs'})';
    var expr = (a - 1).abs() < 1e-12
        ? body
        : (a + 1).abs() < 1e-12
        ? '−$body'
        : '${_numStr(a)} $body';
    if (q > 1e-12) {
      expr = '$expr + ${_numStr(q)}';
    } else if (q < -1e-12) {
      expr = '$expr − ${_numStr(-q)}';
    }
    return 'y = $expr';
  }

  MathProblem _tanGraphMc({
    required String stem,
    required String correct,
    required List<String> distractors,
    required String explanation,
    required GeometryDiagramExtras extras,
  }) => _geoMc4(
    stem: stem,
    correct: correct,
    explanation: explanation,
    extras: extras,
    distractors: distractors,
  );

  /// 숫자·식 뒤 조사 (받침 유무). 끝 글자가 숫자면 읽는 소리로, x·π·문자면 받침 없음.
  String _jo(Object v, String withBatchim, String without) {
    var s = '$v'.trimRight();
    while (s.isNotEmpty && ')]}|'.contains(s[s.length - 1])) {
      s = s.substring(0, s.length - 1);
    }
    // 분수 n/d 는 'd분의 n' 으로 읽으므로 분자의 끝소리를 본다.
    final frac = RegExp(r'([^\s/(,]+)/\d+$').firstMatch(s);
    if (frac != null) s = frac.group(1)!;
    if (s.isEmpty) return without;
    final c = s.codeUnitAt(s.length - 1);
    if (c >= 0xAC00 && c <= 0xD7A3) {
      return (c - 0xAC00) % 28 != 0 ? withBatchim : without;
    }
    final ch = s[s.length - 1];
    if ('0123456789'.contains(ch)) {
      return '013678'.contains(ch) ? withBatchim : without;
    }
    return without;
  }

  /// 그래프 줄기 확장 문항. 문제마다 실제 값(점·이동량·주기·점근선)을 문장에 넣어
  /// 서로 다른 문항이 되게 하고, 그림 라벨은 정답 식을 보이지 않는다(y = f(x)).
  List<MathProblem> _expandedTrigGraphPool(String levelId) {
    final n = int.tryParse(levelId.substring(6)) ?? 0;
    final isCos = n >= 12 && n <= 17;
    final isTan = n >= 18 && n <= 21;
    final fn = isCos ? 'cos' : isTan ? 'tan' : 'sin';
    final base = 'y = $fn x';
    final out = <MathProblem>[];
    final seen = <String>{};

    GeometryDiagramExtras extras(double a, double b, double p, double q, String formula) {
      if (isTan) {
        return _tanGraphExtras(a: a, b: b, pPi: p, q: q, formula: formula);
      }
      return _sinGraphExtras(a: a, b: b, pPi: p, q: q, formula: formula, cos: isCos);
    }

    // 화면 표기는 유니코드 마이너스로 통일한다.
    String u(String v) => v.replaceAll('-', '−');
    String num(double v) => u(_numStr(v));
    String expr({double a = 1, double b = 1, double p = 0, double q = 0}) => u(isTan
        ? _fmtTanExpr(a: a, b: b, pPi: p, q: q)
        : _fmtTrigExpr(fn: fn, a: a, b: b, pPi: p, q: q));

    /// 정답과 같거나 서로 겹치는 오답은 버리고 예비 후보로 채운다.
    List<String> pick(String correct, List<String> first, List<String> spare) {
      final res = <String>[];
      for (final d in [...first, ...spare]) {
        if (d != correct && !res.contains(d)) res.add(d);
        if (res.length == 3) break;
      }
      return res;
    }

    void add({
      required String stem,
      required String correct,
      required List<String> distractors,
      required String explanation,
      required GeometryDiagramExtras ex,
    }) {
      if (!seen.add(stem)) return;
      out.add(_geoMc4(
        stem: stem,
        correct: correct,
        distractors: distractors,
        explanation: explanation,
        extras: ex,
      ));
    }

    String shiftWords(double p) {
      final v = _fmtPPi(p.abs());
      return p > 0 ? '오른쪽으로 $v만큼' : '왼쪽으로 $v만큼';
    }

    String vertWords(double q) {
      final v = num(q.abs());
      return q > 0 ? '위로 $v만큼' : '아래로 $v만큼';
    }

    // ── 06·12: 기본 그래프의 함숫값 ──
    if (!isTan && (n == 6 || n == 12)) {
      final samples = isCos
          ? <(String, String)>[
              ('0', '1'), ('π/2', '0'), ('π', '−1'), ('3π/2', '0'),
              ('2π', '1'), ('π/3', '1/2'), ('π/4', '√2/2'), ('2π/3', '−1/2'),
            ]
          : <(String, String)>[
              ('0', '0'), ('π/2', '1'), ('π', '0'), ('3π/2', '−1'),
              ('π/6', '1/2'), ('π/4', '√2/2'), ('5π/6', '1/2'), ('7π/6', '−1/2'),
            ];
      for (final (x, ans) in samples) {
        add(
          stem: '$base의 그래프에서 x = $x일 때 y의 값은?',
          correct: ans,
          distractors: pick(ans, const ['0', '1', '−1', '1/2', '√2/2', '√3/2'], const []),
          explanation: '$base에 x = $x${_jo(x, '을', '를')} 넣으면 '
              'y = $fn $x = $ans${_jo(ans, '이야', '야')}.',
          ex: extras(1, 1, 0, 0, base),
        );
      }
      return out;
    }

    // ── 07·13·19: 세로 배율 a ──
    if ((!isTan && (n == 7 || n == 13)) || (isTan && n == 19)) {
      for (final a in <double>[1 / 2, 2, 3, 3 / 2, -1, -2, -1 / 2, -3]) {
        final f = expr(a: a);
        final av = num(a);
        final String stem;
        final String why;
        if (isTan) {
          stem = '점근선이 x = π/2 + kπ이고 점 (π/4, $av)${_jo(av, '을', '를')} 지나는 그래프의 식은? (k는 정수)';
          why = 'y = a tan x에서 x = π/4이면 tan(π/4) = 1이라 y = a야. 그래서 a = $av이고 식은 $f${_jo(f, '이야', '야')}.';
        } else {
          final m = num(a.abs());
          final x0 = isCos ? '0' : 'π/2';
          stem = '최댓값 $m, 최솟값 −$m이고 x = $x0에서 y = $av인 그래프의 식은?';
          why = '최댓값과 최솟값으로 |a| = $m${_jo(m, '이야', '야')}. '
              'x = $x0에서 $fn $x0 = 1이라 y = a이므로 a = $av이고 식은 $f${_jo(f, '이야', '야')}.';
        }
        add(
          stem: stem,
          correct: f,
          distractors: pick(f, [expr(a: -a), expr(a: a * 2), expr(b: 2, a: a)], [expr(a: a + 1), expr(q: a)]),
          explanation: why,
          ex: extras(a, 1, 0, 0, 'y = f(x)'),
        );
      }
      return out;
    }

    // ── 08·14·20: 주기 b ──
    if ((!isTan && (n == 8 || n == 14)) || (isTan && n == 20)) {
      const widths = <double>[1 / 2, 2, 3, 4, 1 / 3, 3 / 2];
      for (final b in widths) {
        final f = expr(b: b);
        final period = isTan ? _fmtPPi(1 / b) : _fmtPPi(2 / b);
        final others = [for (final w in <double>[1, ...widths]) if (w != b) expr(b: w)];
        final stem = isTan
            ? '이웃한 두 점근선 사이의 간격이 $period이고 원점을 지나는 y = tan bx (b > 0)의 식은?'
            : '최댓값 1, 최솟값 −1이고 기본주기가 $period인 y = $fn bx (b > 0)의 식은?';
        final why = isTan
            ? '탄젠트의 주기는 T = π/b야. π/b = $period이므로 b = ${num(b)}이고 식은 $f${_jo(f, '이야', '야')}.'
            : '사인·코사인의 주기는 T = 2π/b야. 2π/b = $period이므로 b = ${num(b)}이고 식은 $f${_jo(f, '이야', '야')}.';
        add(
          stem: stem,
          correct: f,
          distractors: pick(f, others, const []),
          explanation: why,
          ex: extras(1, b, 0, 0, 'y = f(x)'),
        );
      }
      return out;
    }

    // ── 18: tan x 의 값·점근선 ──
    if (isTan && n == 18) {
      const samples = <(String, String)>[
        ('0', '0'), ('π/4', '1'), ('−π/4', '−1'), ('π', '0'),
        ('3π/4', '−1'), ('5π/4', '1'), ('π/3', '√3'), ('π/6', '√3/3'),
      ];
      for (final (x, ans) in samples) {
        add(
          stem: '$base에서 x = $x일 때 y의 값은?',
          correct: ans,
          distractors: pick(ans, const ['0', '1', '−1', '√3', '√3/3', '정의되지 않음'], const []),
          explanation: 'tan x는 sin x를 cos x로 나눈 값이야. x = $x${_jo(x, '을', '를')} 넣으면 y = $ans${_jo(ans, '이야', '야')}.',
          ex: extras(1, 1, 0, 0, base),
        );
      }
      return out;
    }

    // ── 09·15: 좌우 이동 p / 10·16: 상하(+좌우) 이동 ──
    if (!isTan && (n == 9 || n == 15 || n == 10 || n == 16)) {
      const shifts = <double>[1 / 6, 1 / 4, 1 / 3, 1 / 2, -1 / 4, -1 / 3, -1 / 6, 2 / 3];
      const levels = <double>[2, -1, 1, -2, 3, -3, 1, -1];
      final withQ = n == 10 || n == 16;
      for (var i = 0; i < shifts.length; i++) {
        final p = shifts[i];
        final q = withQ ? levels[i] : 0.0;
        final f = expr(p: p, q: q);
        final move = withQ ? '${shiftWords(p)}, ${vertWords(q)}' : shiftWords(p);
        add(
          stem: '$base의 그래프를 $move 평행이동한 그래프의 식은?',
          correct: f,
          distractors: pick(f, [expr(p: -p, q: q), expr(p: p, q: -q), expr(p: -p, q: -q)], [expr(p: p), expr(q: q), expr(b: 2, p: p, q: q)]),
          explanation: '오른쪽으로 p만큼 옮기면 x 자리에 x − p, 위로 q만큼 옮기면 뒤에 + q를 써. '
              '그래서 $move 옮긴 식은 $f${_jo(f, '이야', '야')}.',
          ex: extras(1, 1, p, q, 'y = f(x)'),
        );
      }
      return out;
    }

    // ── 11·17·21: 종합 y = a f(b(x − p)) + q ──
    const specs = <(double, double, double, double)>[
      (2, 2, 1 / 4, 1), (3, 1 / 2, 1 / 3, -1), (1 / 2, 3, 1 / 6, 2),
      (2, 3, -1 / 6, -2), (3, 2, 1 / 2, 1), (3 / 2, 2, -1 / 4, 0),
      (2, 1 / 2, 1 / 2, 3), (1, 4, 1 / 4, -1),
    ];
    for (final (a, b, p, q) in specs) {
      final f = expr(a: a, b: b, p: p, q: q);
      final period = isTan ? _fmtPPi(1 / b) : _fmtPPi(2 / b);
      final av = num(a);
      final move = q == 0 ? shiftWords(p) : '${shiftWords(p)}, ${vertWords(q)}';
      final stem = isTan
          ? 'y = a tan bx (a > 0, b > 0) 꼴에서 세로 배율 $av, 주기 $period인 그래프를 $move 평행이동한 그래프의 식은?'
          : 'y = a $fn bx (a > 0, b > 0) 꼴에서 진폭 $av, 주기 $period인 그래프를 $move 평행이동한 그래프의 식은?';
      add(
        stem: stem,
        correct: f,
        distractors: pick(f, [
          expr(a: a, b: b, p: -p, q: q),
          expr(a: a, b: b, p: p, q: -q),
          expr(a: b, b: a, p: p, q: q),
        ], [
          expr(a: a, b: b * 2, p: p, q: q),
          expr(a: a + 1, b: b, p: p, q: q),
        ]),
        explanation: isTan
            ? '세로 배율이 a = $av, 주기 π/b = $period에서 b = ${num(b)}, '
                '${shiftWords(p)} 이동이라 p = ${p < 0 ? '−' : ''}${_fmtPPi(p.abs())}, q = ${num(q)}${_jo(num(q), '이야', '야')}. 그래서 $f${_jo(f, '이야', '야')}.'
            : '진폭 |a| = $av, 주기 2π/b = $period에서 b = ${num(b)}, '
                '${shiftWords(p)} 이동이라 p = ${p < 0 ? '−' : ''}${_fmtPPi(p.abs())}, q = ${num(q)}${_jo(num(q), '이야', '야')}. 그래서 $f${_jo(f, '이야', '야')}.',
        ex: extras(a, b, p, q, 'y = f(x)'),
      );
    }
    return out;
  }

  /// 53·54·67~70의 핵심 개념을 숫자만 바꾸는 방식이 아니라
  /// 정의·공식·적용·검산 유형으로 넓힌다.
  List<MathProblem> _expandedTrigConceptPool(String levelId) {
    final n = int.tryParse(levelId.substring(6)) ?? 0;
    final out = <MathProblem>[];
    for (var i = 0; i < 24; i++) {
      final setNo = i + 1;
      if (n == 53) {
        if (i % 3 == 0) {
          final q = 1 + (i ~/ 3) % 4;
          final sign = q == 1
              ? '양수'
              : q == 2
                  ? '음수'
                  : q == 3
                      ? '음수'
                      : '양수';
          out.add(_geoMc4(
            stem: '세트 $setNo: θ가 제$q사분면일 때 sin θ·tan θ의 부호는?',
            correct: sign,
            distractors: const ['양수', '음수', '0', '판단할 수 없음'],
            explanation: '제$q사분면에서 sin θ와 tan θ의 부호를 확인해 곱해.',
            extras: _trigConceptExtras('단위원 부호'),
          ));
        } else if (i % 3 == 1) {
          final transforms = <(String, String)>[
            ('sin(π−θ)', 'sin θ'),
            ('sin(π+θ)', '−sin θ'),
            ('cos(π−θ)', '−cos θ'),
            ('cos(π+θ)', '−cos θ'),
            ('sin(π/2−θ)', 'cos θ'),
            ('cos(π/2−θ)', 'sin θ'),
            ('sin(−θ)', '−sin θ'),
            ('cos(−θ)', 'cos θ'),
          ];
          final (left, right) = transforms[(i ~/ 3) % transforms.length];
          out.add(_geoMc4(
            stem: '세트 $setNo: $left와 같은 식은?',
            correct: right,
            distractors: const ['sin θ', '−sin θ', 'cos θ', '−cos θ'],
            explanation: '$left의 동경 대칭을 단위원의 좌표로 확인해.',
            extras: _trigConceptExtras('각변환'),
          ));
        } else {
          final theta = ['π/6', 'π/4', 'π/3', 'π/2'][i ~/ 3 % 4];
          final answer = theta == 'π/6'
              ? '1/2'
              : theta == 'π/4'
                  ? '√2/2'
                  : theta == 'π/3'
                      ? '√3/2'
                      : '1';
          out.add(_geoMc4(
            stem: '세트 $setNo: sin $theta의 값은?',
            correct: answer,
            distractors: const ['1/2', '√2/2', '√3/2', '1'],
            explanation: '특수각의 단위원 좌표에서 세로 좌표를 읽어.',
            extras: _trigConceptExtras('특수각'),
          ));
        }
        continue;
      }

      if (n == 54) {
        final values = <(String, String, List<String>)>[
          ('sin θ=1/2, 0≤θ<2π', 'π/6, 5π/6', ['π/6', 'π/3, 2π/3', 'π/4, 3π/4']),
          ('cos θ=1/2, 0≤θ<2π', 'π/3, 5π/3', ['π/6, 5π/6', 'π/4, 7π/4', 'π/3']),
          ('tan θ=1, 0≤θ<2π', 'π/4, 5π/4', ['π/4', 'π/2, 3π/2', 'π/3, 4π/3']),
          ('sin θ=−1, 0≤θ<2π', '3π/2', ['π/2', 'π', '0']),
        ];
        final (condition, answer, bad) = values[i % values.length];
        out.add(_geoMc4(
          stem: '세트 $setNo: $condition일 때 θ를 모두 고르면?',
          correct: answer,
          distractors: bad,
          explanation: '한 바퀴의 단위원에서 같은 값이 되는 대칭점을 찾아.',
          extras: _trigConceptExtras('삼각함수 방정식'),
        ));
        continue;
      }

      if (n == 67) {
        final sum = i.isEven ? 'α+β' : 'α−β';
        final answer = i.isEven
            ? 'sinα cosβ + cosα sinβ'
            : 'sinα cosβ − cosα sinβ';
        out.add(_geoMc4(
          stem: '세트 $setNo: sin($sum)를 전개한 식은?',
          correct: answer,
          distractors: const [
            'sinα sinβ + cosα cosβ',
            'sinα cosβ − cosα sinβ',
            'sinα + sinβ',
          ],
          explanation: '덧셈정리에 α와 β를 그대로 대입해.',
          extras: _trigConceptExtras('덧셈정리'),
        ));
        continue;
      }

      if (n == 68) {
        final answer = i.isEven ? '2 sin θ cos θ' : '2cos²θ−1';
        out.add(_geoMc4(
          stem: '세트 $setNo: ${i.isEven ? 'sin 2θ' : 'cos 2θ'}를 알맞게 나타낸 것은?',
          correct: answer,
          distractors: const ['sin θ+cos θ', 'sin²θ+cos²θ', '1−2cos²θ'],
          explanation: '덧셈정리에서 두 각을 θ로 같게 둬.',
          extras: _trigConceptExtras('배각·반각'),
        ));
        continue;
      }

      if (n == 69) {
        final a = 1 + i % 4;
        final b = 2 + (i ~/ 4) % 4;
        final radius = '${a == 1 && b == 1 ? '√2' : '√(${a * a + b * b})'}';
        out.add(_geoMc4(
          stem: '세트 $setNo: ${a}sin θ+${b}cos θ의 최댓값은?',
          correct: radius,
          distractors: ['$a+$b', '${a * b}', '√${a + b}'],
          explanation: '합성하면 진폭 R=√(a²+b²)이고 최댓값도 R이야.',
          extras: _trigConceptExtras('합성'),
        ));
        continue;
      }

      final inequalities = <(String, String, List<String>)>[
        ('0≤θ<2π에서 sin θ>0', '0<θ<π', ['π<θ<2π', 'θ=π/2', '모든 실수']),
        ('0≤θ<2π에서 cos θ<0', 'π/2<θ<3π/2', ['0<θ<π/2', 'π<θ<2π', '모든 실수']),
        ('0≤θ<2π에서 tan θ>0', '0<θ<π/2 또는 π<θ<3π/2', ['π/2<θ<π', '0<θ<π', '모든 실수']),
        ('0≤θ<2π에서 sin θ≤0', 'θ=0 또는 π≤θ<2π', ['0<θ<π', 'π/2<θ<3π/2', '모든 실수']),
      ];
      final (condition, answer, distractors) = inequalities[i % inequalities.length];
      out.add(_geoMc4(
        stem: '세트 $setNo: $condition의 해는?',
        correct: answer,
        distractors: distractors,
        explanation: '등호로 경계를 찾고, 단위원에서 부등호에 맞는 호를 골라.',
        extras: _trigConceptExtras('삼각함수 부등식'),
      ));
    }
    return out;
  }

  List<MathProblem> _tanGraphBasePool() {
    final formula = _fmtTanExpr();
    final extras = _tanGraphExtras(
      a: 1,
      b: 1,
      pPi: 0,
      q: 0,
      formula: formula,
      caption: '주기 π · 점근선 x=π/2+kπ · 영점 x=kπ',
    );
    return [
      _tanGraphMc(
        stem: '다음 그래프의 기본식으로 알맞은 것은?\n(주기 π, x=π/2에서 점근선, 원점 통과)',
        correct: formula,
        distractors: const ['y = sin x', 'y = cos x', 'y = tan(2x)', 'y = 2 tan x'],
        explanation: '주기 π이고 x=π/2에서 점근선이 생기며 tan 0=0이므로 원점을 통과해. → $formula',
        extras: extras,
      ),
      _tanGraphMc(
        stem: 'y=tan x의 기본주기는?',
        correct: 'π',
        distractors: const ['2π', 'π/2', '4π', '1'],
        explanation: 'tan(x+π)=tan x이므로 최소 양의 주기는 π야.',
        extras: extras,
      ),
      _tanGraphMc(
        stem: 'y=tan x의 수직점근선으로 알맞은 것은?',
        correct: 'x=π/2+kπ (k∈ℤ)',
        distractors: const ['x=kπ', 'y=π/2+kπ', 'x=2kπ', 'y=kπ'],
        explanation: 'cos x=0인 곳에서 tan x가 정의되지 않아. 따라서 x=π/2+kπ야.',
        extras: extras,
      ),
      _tanGraphMc(
        stem: 'y=tan x의 영점으로 알맞은 것은?',
        correct: 'x=kπ (k∈ℤ)',
        distractors: const ['x=π/2+kπ', 'x=π/4+kπ', 'y=kπ', 'x=2kπ+π/2'],
        explanation: 'tan x=0은 sin x=0인 곳이므로 x=kπ야.',
        extras: extras,
      ),
      _tanGraphMc(
        stem: 'tan(π/4)의 값은?',
        correct: '1',
        distractors: const ['0', '−1', '√3', '정의되지 않음'],
        explanation: '45°에서 sin과 cos의 값이 같으므로 tan(π/4)=1이야.',
        extras: extras,
      ),
      _tanGraphMc(
        stem: 'y=tan x의 치역으로 알맞은 것은?',
        correct: '모든 실수',
        distractors: const ['[−1,1]', '[0,∞)', '모든 양의 실수', '−1≤y≤1'],
        explanation: '각 점근선 사이의 한 가지에서 tan x는 모든 실수 값을 가져.',
        extras: extras,
      ),
    ];
  }

  List<MathProblem> _tanGraphScalePool() {
    final items = <MathProblem>[];
    for (final a in [2.0, 3.0, 0.5, -1.0]) {
      final formula = _fmtTanExpr(a: a);
      final extras = _tanGraphExtras(
        a: a,
        b: 1,
        pPi: 0,
        q: 0,
        formula: formula,
        caption: 'a=${_numStr(a)} · 주기 π · 점근선 불변',
      );
      items.add(
        _tanGraphMc(
          stem: '그래프의 세로 방향 변화가 ${_numStr(a)}배이고 점근선은 그대로일 때 식은?',
          correct: formula,
          distractors: [
            _fmtTanExpr(a: a.abs() + 1),
            _fmtTanExpr(b: a.abs() == 2 ? 3 : 2),
            _fmtTanExpr(q: a.abs()),
            'y = tan x',
          ],
          explanation: 'y=a tan x에서 a는 각 가지의 가파름과 방향을 바꾸고, 주기와 점근선 위치는 바꾸지 않아. → $formula',
          extras: extras,
        ),
      );
    }
    return [
      ...items,
      _tanGraphMc(
        stem: 'y=−2 tan x와 y=tan x를 비교한 설명으로 옳은 것은?',
        correct: 'x축 대칭 후 세로로 2배 늘어난다',
        distractors: const ['주기가 2π가 된다', '점근선이 x=π로 이동한다', '정의역이 절반이 된다', 'x축 방향으로 2배 늘어난다'],
        explanation: '계수 a=−2는 부호로 x축 대칭을 만들고 절댓값 2로 세로 방향을 두 배로 만들어.',
        extras: _tanGraphExtras(a: -2, b: 1, pPi: 0, q: 0, formula: 'y = −2 tan x', caption: '세로 확대 · x축 대칭'),
      ),
    ];
  }

  List<MathProblem> _tanGraphPeriodPool() {
    final items = <MathProblem>[];
    for (final b in [2.0, 3.0, 0.5]) {
      final formula = _fmtTanExpr(b: b);
      final period = b == 2 ? 'π/2' : b == 3 ? 'π/3' : '2π';
      items.add(
        _tanGraphMc(
          stem: 'y=tan(bx)의 기본주기가 $period일 때 식으로 알맞은 것은?',
          correct: formula,
          distractors: [
            _fmtTanExpr(a: b),
            _fmtTanExpr(b: b == 2 ? 3 : 2),
            _fmtTanExpr(q: b),
            'y = tan x',
          ],
          explanation: 'tan(bx)의 주기는 T=π/|b|야. b=${_numStr(b)}이므로 T=$period → $formula',
          extras: _tanGraphExtras(a: 1, b: b, pPi: 0, q: 0, formula: formula, caption: '주기 $period'),
        ),
      );
    }
    return [
      ...items,
      _tanGraphMc(
        stem: 'y=tan(2x)의 점근선으로 알맞은 것은?',
        correct: 'x=π/4+kπ/2 (k∈ℤ)',
        distractors: const ['x=π/2+kπ', 'x=kπ/2', 'y=π/4+kπ/2', 'x=2kπ'],
        explanation: '2x=π/2+kπ를 풀면 x=π/4+kπ/2야.',
        extras: _tanGraphExtras(a: 1, b: 2, pPi: 0, q: 0, formula: 'y = tan(2x)', caption: '점근선 간격 π/2'),
      ),
    ];
  }

  List<MathProblem> _tanGraphFullPool() {
    final specs = <({double a, double b, double pPi, double q})>[
      (a: 2, b: 1, pPi: 0.5, q: 1),
      (a: -1, b: 2, pPi: 0.25, q: -1),
      (a: 3, b: 0.5, pPi: 1 / 3, q: 2),
      (a: 0.5, b: 3, pPi: 0, q: -2),
      (a: -2, b: 1, pPi: -0.5, q: 0),
      (a: 1, b: 2, pPi: 1 / 6, q: 1),
    ];
    final items = <MathProblem>[];
    for (final s in specs) {
      final formula = _fmtTanExpr(a: s.a, b: s.b, pPi: s.pPi, q: s.q);
      final period = _fmtPPi(1 / s.b.abs());
      final extras = _tanGraphExtras(
        a: s.a,
        b: s.b,
        pPi: s.pPi,
        q: s.q,
        formula: formula,
        caption: '세로 계수 ${_numStr(s.a)} · 주기 $period · 이동 p,q',
      );
      items.add(
        _tanGraphMc(
          stem: '다음 조건을 만족하는 식을 골라.\n'
              '세로 계수 ${_numStr(s.a)}, 주기 $period, '
              '${s.pPi == 0 ? '좌우 이동 없음' : s.pPi > 0 ? '오른쪽으로 ${_fmtPPi(s.pPi)}만큼' : '왼쪽으로 ${_fmtPPi(-s.pPi)}만큼'}, '
              '${s.q == 0 ? '상하 이동 없음' : s.q > 0 ? '위로 ${_numStr(s.q)}만큼' : '아래로 ${_numStr(-s.q)}만큼'}',
          correct: formula,
          distractors: [
            _fmtTanExpr(a: s.a, b: s.b, pPi: -s.pPi, q: s.q),
            _fmtTanExpr(a: s.a, b: s.b, pPi: s.pPi, q: -s.q),
            _fmtTanExpr(a: s.b, b: s.a, pPi: s.pPi, q: s.q),
            _fmtTanExpr(),
          ],
          explanation: '표준형 y=a tan b(x−p)+q에서 a는 세로 크기, b는 주기, p는 좌우, q는 상하 이동을 결정해. → $formula',
          extras: extras,
        ),
      );
    }
    return [
      ...items,
      _tanGraphMc(
        stem: 'y=a tan b(x−p)+q에서 점근선의 위치에 직접 영향을 주는 것은?',
        correct: 'b와 p',
        distractors: const ['a만', 'q만', 'a와 q', 'a와 b만'],
        explanation: '점근선은 b(x−p)=π/2+kπ에서 정해지므로 b와 p가 위치를 결정해.',
        extras: _tanGraphExtras(a: 2, b: 2, pPi: 0.25, q: 1, formula: 'y = 2 tan 2(x−π/4)+1', caption: '점근선 이동'),
      ),
    ];
  }

  // ═══════ H-GEO-02 부채꼴 · H-GEO-03 삼각형 넓이 ═══════

  static int _gcdInt(int a, int b) {
    a = a.abs();
    b = b.abs();
    while (b != 0) {
      final t = a % b;
      a = b;
      b = t;
    }
    return a == 0 ? 1 : a;
  }

  /// (num/den)·π → 기약 분수 문자열
  static String _piFrac(int num, int den) {
    if (num == 0) return '0';
    var n = num;
    var d = den;
    final g = _gcdInt(n, d);
    n ~/= g;
    d ~/= g;
    if (d < 0) {
      n = -n;
      d = -d;
    }
    if (d == 1) {
      if (n == 1) return 'π';
      if (n == -1) return '−π';
      return '${n}π';
    }
    if (n == 1) return 'π/$d';
    if (n == -1) return '−π/$d';
    return '${n}π/$d';
  }

  /// θ = (a/b)π
  static String _thetaPi(int a, int b) => _piFrac(a, b);

  GeometryDiagramExtras _sectorExtras(String caption) {
    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.elementaryCircle,
      labels: const ['sector'],
      markedSides: ['r', caption, 'l=rθ'],
      role: GeometryDiagramRole.essential,
    );
  }

  GeometryDiagramExtras _triSinExtras(String caption) {
    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.elementaryTriangleArea,
      labels: [caption],
      markedSides: const ['b', 'a', 'h'],
      showHeightLine: true,
      role: GeometryDiagramRole.essential,
    );
  }

  /// H-GEO-02: 부채꼴 — r, l, θ, S 중 일부 → 나머지
  /// 각은 항상 π 꼴 (N rad 표기 없음)
  List<MathProblem> _sectorArcAreaPool() {
    final items = <MathProblem>[];

    // ── 호 길이 l = rθ ──
    for (final r in [3, 4, 5, 6, 8, 10, 12]) {
      for (final (a, b) in [
        (1, 3),
        (1, 2),
        (2, 3),
        (1, 4),
        (3, 2),
        (5, 6),
        (1, 6),
      ]) {
        final th = _thetaPi(a, b);
        final ans = _piFrac(r * a, b);
        items.add(
          _geoMc4(
            stem: '반지름의 길이가 $r 인 부채꼴의 중심각이 $th 일 때, 호의 길이는?',
            correct: ans,
            explanation:
                '【공식】 l = rθ  (θ: 호도법, π 꼴)\n'
                'l = $r × $th = $ans',
            extras: _sectorExtras('l=?'),
            distractors: [
              _piFrac(r * a, b + 1 > b ? b + 1 : b + 2),
              _piFrac(r * a * 2, b),
              _piFrac((r + 1) * a, b),
              _piFrac(r * a, 2 * b),
            ],
          ),
        );
      }
    }

    // ── θ = l/r ──
    for (final r in [4, 5, 6, 8, 10, 12]) {
      for (final (a, b) in [(1, 3), (1, 2), (2, 3), (1, 4), (5, 6), (2, 5)]) {
        final lStr = _piFrac(r * a, b);
        final ans = _thetaPi(a, b);
        items.add(
          _geoMc4(
            stem: '반지름 $r , 호의 길이 $lStr 인 부채꼴의 중심각은?',
            correct: ans,
            explanation:
                '【공식】 θ = l/r\n'
                'θ = ($lStr) / $r = $ans',
            extras: _sectorExtras('θ=?'),
            distractors: [
              _thetaPi(a + 1, b),
              _thetaPi(a, b * 2),
              _thetaPi(2 * a, b),
              '2π',
            ],
          ),
        );
      }
    }

    // ── r = l/θ ──
    for (final r in [3, 4, 5, 6, 8, 9, 10]) {
      for (final (a, b) in [(1, 2), (1, 3), (2, 3), (1, 4), (3, 2)]) {
        final lStr = _piFrac(r * a, b);
        final th = _thetaPi(a, b);
        items.add(
          _geoMc4(
            stem: '중심각 $th , 호의 길이 $lStr 인 부채꼴의 반지름은?',
            correct: '$r',
            explanation:
                '【공식】 r = l/θ\n'
                'r = ($lStr) / ($th) = $r',
            extras: _sectorExtras('r=?'),
            distractors: [
              '${r + 1}',
              '${r + 2}',
              '${r * 2}',
              '${r > 1 ? r - 1 : r + 3}',
            ],
          ),
        );
      }
    }

    // ── 넓이 S = 1/2 r² θ ──
    for (final r in [2, 3, 4, 5, 6, 8]) {
      for (final (a, b) in [(1, 3), (1, 2), (2, 3), (1, 4), (1, 6), (1, 1)]) {
        final th = _thetaPi(a, b);
        // S = 1/2 r² (a/b)π = (r² a /(2b)) π
        final ans = _piFrac(r * r * a, 2 * b);
        items.add(
          _geoMc4(
            stem: '반지름 $r , 중심각 $th 인 부채꼴의 넓이는?',
            correct: ans,
            explanation:
                '【공식】 S = 1/2 r² θ\n'
                'S = 1/2 · ${r * r} · $th = $ans',
            extras: _sectorExtras('S=?'),
            distractors: [
              _piFrac(r * r * a, b), // 1/2 누락
              _piFrac(r * a, 2 * b), // r 한 번만
              _piFrac(r * r * a, 4 * b),
              _piFrac(2 * r * r * a, 2 * b),
            ],
          ),
        );
      }
    }

    // ── θ = 2S/r² ──
    for (final r in [2, 3, 4, 6]) {
      for (final (a, b) in [(1, 2), (1, 3), (2, 3), (1, 1)]) {
        final sStr = _piFrac(r * r * a, 2 * b);
        final ans = _thetaPi(a, b);
        items.add(
          _geoMc4(
            stem: '반지름 $r , 넓이 $sStr 인 부채꼴의 중심각은?',
            correct: ans,
            explanation:
                '【공식】 S = 1/2 r² θ  →  θ = 2S / r²\n'
                'θ = 2·($sStr) / ${r * r} = $ans',
            extras: _sectorExtras('θ=?'),
            distractors: [
              _thetaPi(a, 2 * b),
              _thetaPi(2 * a, b),
              _piFrac(r * r * a, 2 * b),
              'π/2',
            ],
          ),
        );
      }
    }

    // ── r from S and θ: r² = 2S/θ ──
    // pick cases where r is integer: 2S/θ = r²
    for (final r in [2, 3, 4, 5, 6]) {
      for (final (a, b) in [(1, 2), (1, 3), (2, 3), (1, 1), (1, 4)]) {
        final sStr = _piFrac(r * r * a, 2 * b);
        final th = _thetaPi(a, b);
        items.add(
          _geoMc4(
            stem: '중심각 $th , 넓이 $sStr 인 부채꼴의 반지름은?',
            correct: '$r',
            explanation:
                '【공식】 S = 1/2 r² θ  →  r² = 2S / θ\n'
                'r² = 2·($sStr) / ($th) = ${r * r}\n'
                'r = $r  (r>0)',
            extras: _sectorExtras('r=?'),
            distractors: [
              '${r + 1}',
              '${r * 2}',
              '${r + 2}',
              '${r > 1 ? r - 1 : 8}',
            ],
          ),
        );
      }
    }

    // ── S = 1/2 r l  (l 과 r 로 넓이) ──
    for (final r in [3, 4, 5, 6, 8]) {
      for (final (a, b) in [(1, 2), (1, 3), (2, 3), (1, 4)]) {
        final lStr = _piFrac(r * a, b);
        // S = 1/2 r l = 1/2 r · (r a/b)π = (r² a /(2b))π
        final ans = _piFrac(r * r * a, 2 * b);
        items.add(
          _geoMc4(
            stem: '반지름 $r , 호의 길이 $lStr 인 부채꼴의 넓이는?',
            correct: ans,
            explanation:
                '【관계】 l = rθ 이므로 S = 1/2 r² θ = 1/2 r · l\n'
                'S = 1/2 · $r · ($lStr) = $ans',
            extras: _sectorExtras('S=1/2 rl'),
            distractors: [
              _piFrac(r * r * a, b),
              _piFrac(r * a, 2 * b),
              lStr,
              _piFrac(r * a, b),
            ],
          ),
        );
      }
    }

    // ── l from S, r: l = 2S/r ──
    for (final r in [3, 4, 6, 8]) {
      for (final (a, b) in [(1, 2), (1, 3), (2, 3)]) {
        final sStr = _piFrac(r * r * a, 2 * b);
        final ans = _piFrac(r * a, b);
        items.add(
          _geoMc4(
            stem: '반지름 $r , 넓이 $sStr 인 부채꼴의 호의 길이는?',
            correct: ans,
            explanation:
                '【관계】 S = 1/2 r l  →  l = 2S / r\n'
                'l = 2·($sStr) / $r = $ans',
            extras: _sectorExtras('l=?'),
            distractors: [
              _piFrac(r * a, 2 * b),
              _piFrac(2 * r * a, b),
              sStr,
              _piFrac(r * r * a, 2 * b),
            ],
          ),
        );
      }
    }

    // ── 도(°) → π 변환 후 l 또는 S ──
    const degMap = <int, (int, int)>{
      30: (1, 6),
      45: (1, 4),
      60: (1, 3),
      90: (1, 2),
      120: (2, 3),
      150: (5, 6),
      180: (1, 1),
      270: (3, 2),
    };
    for (final e in degMap.entries) {
      final deg = e.key;
      final (a, b) = e.value;
      final th = _thetaPi(a, b);
      for (final r in [4, 6, 8, 12]) {
        final lAns = _piFrac(r * a, b);
        items.add(
          _geoMc4(
            stem: '반지름 $r , 중심각 $deg° 인 부채꼴의 호의 길이는?',
            correct: lAns,
            explanation:
                '【변환】 $deg° = $deg × (π/180) = $th\n'
                '【호】 l = rθ = $r × $th = $lAns',
            extras: _sectorExtras('l=?'),
            distractors: [
              _piFrac(r * a, 2 * b),
              _piFrac(2 * r * a, b),
              _piFrac(r * a, b + 1),
              '${r * deg}',
            ],
          ),
        );
        final sAns = _piFrac(r * r * a, 2 * b);
        items.add(
          _geoMc4(
            stem: '반지름 $r , 중심각 $deg° 인 부채꼴의 넓이는?',
            correct: sAns,
            explanation:
                '【변환】 $deg° = $th\n'
                '【넓이】 S = 1/2 r² θ = 1/2 · ${r * r} · $th = $sAns',
            extras: _sectorExtras('S=?'),
            distractors: [
              _piFrac(r * r * a, b),
              _piFrac(r * a, 2 * b),
              lAns,
              _piFrac(r * r * a, 4 * b),
            ],
          ),
        );
      }
    }

    // 공식 선택
    items.addAll([
      _geoMc4(
        stem: '호도법에서 반지름 r, 중심각 θ 인 부채꼴의 호의 길이는?',
        correct: 'l = rθ',
        explanation: '초등 l=(θ°/360)·2πr 에 180°=π 대입 → l=rθ.',
        extras: _sectorExtras('l=rθ'),
        distractors: const ['l = 1/2 rθ', 'l = r²θ', 'l = 2πrθ', 'l = θ/r'],
      ),
      _geoMc4(
        stem: '호도법에서 반지름 r, 중심각 θ 인 부채꼴의 넓이는?',
        correct: 'S = 1/2 r² θ',
        explanation: '초등 S=(θ°/360)πr² 에 대입 정리 → S=1/2 r²θ.',
        extras: _sectorExtras('S=1/2 r²θ'),
        distractors: const [
          'S = r² θ',
          'S = 1/2 r θ',
          'S = π r² θ',
          'S = 2 r² θ',
        ],
      ),
      _geoMc4(
        stem: '호의 길이 l 과 반지름 r 로 부채꼴 넓이를 쓰면?',
        correct: 'S = 1/2 r l',
        explanation: 'l=rθ → θ=l/r → S=1/2 r²(l/r)=1/2 rl.',
        extras: _sectorExtras('S=1/2 rl'),
        distractors: const ['S = r l', 'S = 1/2 l / r', 'S = 2 r l', 'S = l / r'],
      ),
    ]);

    return items;
  }

  /// 1/2 · p · q · sin → 문자열 (sin is 1/2, √2/2, √3/2, 1)
  static String _halfAbSin(int p, int q, String sinVal) {
    // S = (p q / 2) * sin
    if (sinVal == '0') return '0';
    if (sinVal == '1') {
      final v = p * q;
      if (v % 2 == 0) return '${v ~/ 2}';
      return '$v/2';
    }
    if (sinVal == '1/2') {
      // (pq/2)*(1/2)=pq/4
      final n = p * q;
      if (n % 4 == 0) return '${n ~/ 4}';
      if (n % 2 == 0) return '${n ~/ 2}/2';
      return '$n/4';
    }
    if (sinVal == '√2/2') {
      // (pq/2)*(√2/2)= pq√2/4
      final n = p * q;
      if (n % 4 == 0) return '${n ~/ 4}√2';
      if (n % 2 == 0) return '${n ~/ 2}√2/2';
      return '$n√2/4';
    }
    if (sinVal == '√3/2') {
      final n = p * q;
      if (n % 4 == 0) return '${n ~/ 4}√3';
      if (n % 2 == 0) return '${n ~/ 2}√3/2';
      return '$n√3/4';
    }
    return '1/2·$p·$q·$sinVal';
  }

  /// H-GEO-03: 삼각형 넓이 S=1/2 ab sinC , 각은 π 꼴
  List<MathProblem> _triangleAreaSinPool() {
    final items = <MathProblem>[];

    // 특수각 표
    final special = <(int, int, String)>[
      (1, 6, '1/2'), // π/6
      (1, 4, '√2/2'),
      (1, 3, '√3/2'),
      (1, 2, '1'),
      (2, 3, '√3/2'),
      (3, 4, '√2/2'),
      (5, 6, '1/2'),
    ];

    // ── 1/2 ab sinC 기본 ──
    final sides = <(int, int)>[
      (2, 4),
      (3, 4),
      (3, 6),
      (4, 5),
      (4, 6),
      (5, 6),
      (5, 8),
      (6, 6),
      (6, 8),
      (8, 10),
      (2, 6),
      (4, 8),
      (3, 8),
      (5, 12),
    ];
    for (final (a, b) in sides) {
      for (final (pa, pb, sinV) in special) {
        final th = _thetaPi(pa, pb);
        final ans = _halfAbSin(a, b, sinV);
        if (ans.contains('1/2·')) continue;
        items.add(
          _geoMc4(
            stem: '두 변의 길이가 $a, $b 이고 그 끼인각이 $th 인 삼각형의 넓이는?',
            correct: ans,
            explanation:
                '【공식】 S = 1/2 ab sinC\n'
                'sin $th = $sinV\n'
                'S = 1/2 · $a · $b · $sinV = $ans',
            extras: _triSinExtras('1/2 ab sinC'),
            distractors: _triAreaDistractors(ans, a, b, sinV),
          ),
        );
      }
    }

    // ── 이등변: 두 변 r, 끼인각 θ → 1/2 r² sinθ ──
    for (final r in [2, 3, 4, 5, 6, 8]) {
      for (final (pa, pb, sinV) in special) {
        final th = _thetaPi(pa, pb);
        final ans = _halfAbSin(r, r, sinV);
        if (ans.contains('1/2·')) continue;
        items.add(
          _geoMc4(
            stem: '두 변의 길이가 모두 $r 이고 끼인각이 $th 인 이등변삼각형의 넓이는?',
            correct: ans,
            explanation:
                '【공식】 S = 1/2 r² sinθ\n'
                'S = 1/2 · ${r * r} · sin$th = 1/2 · ${r * r} · $sinV = $ans',
            extras: _triSinExtras('이등변'),
            distractors: _triAreaDistractors(ans, r, r, sinV),
          ),
        );
      }
    }

    // ── 부채꼴 속 이등변 삼각형 (같은 그림 맥락) ──
    for (final r in [4, 6, 8]) {
      for (final (pa, pb, sinV) in [
        (1, 3, '√3/2'),
        (1, 2, '1'),
        (1, 6, '1/2'),
        (2, 3, '√3/2'),
      ]) {
        final th = _thetaPi(pa, pb);
        final ans = _halfAbSin(r, r, sinV);
        final sector = _piFrac(r * r * pa, 2 * pb);
        items.add(
          _geoMc4(
            stem:
                '반지름 $r , 중심각 $th 인 부채꼴에서 '
                '두 반지름과 현으로 이루어진 이등변삼각형의 넓이는?',
            correct: ans,
            explanation:
                '【삼각형】 S = 1/2 r² sinθ = 1/2 · ${r * r} · $sinV = $ans\n'
                '(부채꼴 넓이는 $sector 로 다름)',
            extras: _sectorExtras('△ 넓이'),
            distractors: [
              sector,
              ..._triAreaDistractors(ans, r, r, sinV).take(2),
            ],
          ),
        );
      }
    }

    // ── 공식·sin 값 ──
    items.addAll([
      _geoMc4(
        stem: '두 변 a, b 와 끼인각 C 로 삼각형 넓이를 구하는 공식은?',
        correct: 'S = 1/2 ab sinC',
        explanation: '높이 h = b sinC → S = 1/2 a h = 1/2 ab sinC.',
        extras: _triSinExtras('1/2 ab sinC'),
        distractors: const [
          'S = ab sinC',
          'S = 1/2 ab cosC',
          'S = 1/2 (a+b) sinC',
          'S = a + b + sinC',
        ],
      ),
      _geoMc4(
        stem: 'sin(π/3) 의 값은?',
        correct: '√3/2',
        explanation: 'π/3 = 60°, sin 60° = √3/2.',
        extras: _triSinExtras('sin π/3'),
        distractors: const ['1/2', '√2/2', '1', '√3'],
      ),
      _geoMc4(
        stem: 'sin(π/6) 의 값은?',
        correct: '1/2',
        explanation: 'π/6 = 30°, sin 30° = 1/2.',
        extras: _triSinExtras('sin π/6'),
        distractors: const ['√3/2', '√2/2', '1', '0'],
      ),
      _geoMc4(
        stem: 'sin(π/4) 의 값은?',
        correct: '√2/2',
        explanation: 'π/4 = 45°, sin 45° = √2/2.',
        extras: _triSinExtras('sin π/4'),
        distractors: const ['1/2', '√3/2', '1', '√2'],
      ),
      _geoMc4(
        stem: 'sin(2π/3) 의 값은?',
        correct: '√3/2',
        explanation: '2π/3 = 120°, sin 120° = sin 60° = √3/2.',
        extras: _triSinExtras('sin 2π/3'),
        distractors: const ['1/2', '−√3/2', '√2/2', '1'],
      ),
      _geoMc4(
        stem: '두 변 6, 6 끼인각 π/3 인 삼각형 넓이는?',
        correct: '9√3',
        explanation: 'S = 1/2·6·6·(√3/2) = 18·(√3/2) = 9√3.',
        extras: _triSinExtras('1/2 ab sinC'),
        distractors: const ['18√3', '6√3', '9', '3√3'],
      ),
      _geoMc4(
        stem: '두 변 4, 5 끼인각 π/2 인 삼각형 넓이는?',
        correct: '10',
        explanation: 'sin(π/2)=1 → S = 1/2·4·5·1 = 10.',
        extras: _triSinExtras('1/2 ab sinC'),
        distractors: const ['20', '9', '5', '40'],
      ),
      _geoMc4(
        stem: '두 변 8, 6 끼인각 π/6 인 삼각형 넓이는?',
        correct: '12',
        explanation: 'S = 1/2·8·6·(1/2) = 24·(1/2) = 12.',
        extras: _triSinExtras('1/2 ab sinC'),
        distractors: const ['24', '48', '6', '16'],
      ),
      _geoMc4(
        stem: '부채꼴 넓이 1/2 r²θ 와 이등변삼각형 넓이 1/2 r²sinθ 를 비교하면 (0<θ<π)?',
        correct: '삼각형 넓이 < 부채꼴 넓이',
        explanation: '0<θ<π 에서 sinθ < θ 이므로 1/2 r²sinθ < 1/2 r²θ.',
        extras: _sectorExtras('sinθ < θ'),
        distractors: const [
          '항상 같다',
          '삼각형이 항상 더 크다',
          'θ=π/2 에서만 같다',
          '비교할 수 없다',
        ],
      ),
    ]);

    return items;
  }

  List<String> _triAreaDistractors(String correct, int a, int b, String sinV) {
    final pool = <String>{
      _halfAbSin(a, b, '1'), // sin=1 실수
      _halfAbSin(a, b, '1/2'),
      _halfAbSin(a + 1, b, sinV),
      _halfAbSin(a, b + 1, sinV),
      '${a * b}',
      '${a * b ~/ 2}',
      '2√3',
      '3√3',
      '6√3',
      '12',
      '24',
      '√3',
    }..remove(correct);
    return pool.take(4).toList();
  }

  // ═══════ H-GEO-61~65: 일반각 ═══════

  GeometryDiagramExtras _gaExtras({
    required String mode,
    required String caption,
    required num angleDeg,
    num? angle2,
    int? highlightQ,
  }) {
    return GeometryDiagramExtras(
      kind: GeometryDiagramKind.generalAngle,
      labels: [mode, caption, '$angleDeg'],
      markedSides: [
        angle2 == null ? '' : '$angle2',
        highlightQ == null ? '' : '$highlightQ',
      ],
      // 단위원·동경 시각화가 사분면·동격 판정에 직접 도움 → 전 문항 유지
      role: GeometryDiagramRole.essential,
    );
  }

  /// θ → 0 ≤ α < 360 대표각
  static int _stdAngleDeg(int theta) {
    var a = theta % 360;
    if (a < 0) a += 360;
    return a;
  }

  /// 0 < α < 360 사분면 (축이면 0)
  static int _quadrantOfStd(int alpha) {
    if (alpha == 0 || alpha == 90 || alpha == 180 || alpha == 270) return 0;
    if (alpha > 0 && alpha < 90) return 1;
    if (alpha > 90 && alpha < 180) return 2;
    if (alpha > 180 && alpha < 270) return 3;
    if (alpha > 270 && alpha < 360) return 4;
    return 0;
  }

  static String _quadrantLabel(int q) {
    if (q == 0) return '축 위의 각';
    return '제$q사분면';
  }

  /// H-GEO-61: 일반각의 크기 θ = 360n + α
  List<MathProblem> _generalAngleFormPool() {
    final items = <MathProblem>[];

    void addForm(int theta) {
      final alpha = _stdAngleDeg(theta);
      final n = (theta - alpha) ~/ 360;
      items.add(
        _geoMc4(
          stem: '$theta° = 360°·n + α  (0° ≤ α < 360°) 일 때 α 의 값은?',
          correct: '$alpha°',
          explanation:
              '【일반각 표준형】\n'
              '$theta = 360×($n) + $alpha\n'
              '→ α = $alpha°  (0° ≤ α < 360°)',
          extras: _gaExtras(
            mode: 'coterminal',
            caption: '$theta° → α=$alpha°',
            angleDeg: alpha,
            angle2: theta,
          ),
          distractors: [
            '${_stdAngleDeg(theta + 90)}°',
            '${_stdAngleDeg(theta + 180)}°',
            '${_stdAngleDeg(-theta)}°',
            '${(alpha + 360) % 720}°',
          ],
        ),
      );
      items.add(
        _geoMc4(
          stem: '$theta° = 360°·n + α  (0° ≤ α < 360°) 일 때 n 의 값은?',
          correct: '$n',
          explanation:
              '【일반각】 $theta = 360×n + $alpha\n'
              '→ n = $n',
          extras: _gaExtras(
            mode: 'coterminal',
            caption: 'n=$n, α=$alpha°',
            angleDeg: alpha,
          ),
          distractors: ['${n + 1}', '${n - 1}', '${n + 2}', '${-n}'],
        ),
      );
    }

    for (final t in [
      660,
      750,
      420,
      900,
      1080,
      -150,
      -300,
      -870,
      540,
      210,
      1350,
      -450,
      480,
      -720,
      1000,
      -1000,
    ]) {
      addForm(t);
    }

    // 동경이 같은 각 (대표 α 같음)
    final pairs = <(int, int)>[
      (60, 420),
      (60, -300),
      (120, -240),
      (300, 660),
      (210, -150),
      (45, 405),
      (180, -180),
      (270, -90),
    ];
    for (final (a, b) in pairs) {
      items.add(
        _geoMc4(
          stem: '다음 중 $a° 와 동경이 같은 각은?',
          correct: '$b°',
          explanation:
              '【동격】 동경이 같다 ⇔ 360°의 정수 배 차이.\n'
              '$b − $a = ${b - a} = 360×${(b - a) ~/ 360}\n'
              '대표각 모두 ${_stdAngleDeg(a)}°.',
          extras: _gaExtras(
            mode: 'coterminal',
            caption: '동경 일치',
            angleDeg: _stdAngleDeg(a),
            angle2: b,
          ),
          distractors: [
            '${_stdAngleDeg(a + 90)}°',
            '${_stdAngleDeg(a + 180)}°',
            '${-a}°',
            '${a + 30}°',
          ],
        ),
      );
    }

    items.add(
      _geoMc4(
        stem: '다음 중 일반각 660° 를 바르게 나타낸 것은?',
        correct: '360°·1 + 300°',
        explanation: '660 = 360×1 + 300.',
        extras: _gaExtras(
          mode: 'coterminal',
          caption: '660=360+300',
          angleDeg: 300,
          angle2: 660,
        ),
        distractors: const [
          '360°·2 + 60°',
          '360°·1 + 60°',
          '360°·0 + 660°',
          '360°·(−1) + 300°',
        ],
      ),
    );
    items.add(
      _geoMc4(
        stem: '다음 중 −150° 를 바르게 나타낸 것은? (0°≤α<360°)',
        correct: '360°·(−1) + 210°',
        explanation: '−150 = 360×(−1) + 210.',
        extras: _gaExtras(
          mode: 'coterminal',
          caption: '−150 → 210°',
          angleDeg: 210,
          angle2: -150,
        ),
        distractors: const [
          '360°·0 + (−150)°',
          '360°·1 + 210°',
          '360°·(−1) + 150°',
          '360°·(−2) + 210°',
        ],
      ),
    );

    return items;
  }

  /// H-GEO-62: 몇 사분면 (−1500~1500)
  List<MathProblem> _generalAngleQuadrantPool() {
    final items = <MathProblem>[];
    final angles = <int>[
      30,
      120,
      200,
      300,
      450,
      540,
      660,
      750,
      840,
      930,
      1020,
      1110,
      1200,
      1350,
      1440,
      -30,
      -120,
      -200,
      -300,
      -450,
      -540,
      -660,
      -750,
      -870,
      -1000,
      -1200,
      -1350,
      -1500,
      1500,
      810,
      990,
      -210,
      15,
      95,
      185,
      275,
      365,
      -15,
      -95,
      0,
      90,
      180,
      270,
      360,
      -90,
      -180,
    ];
    for (final t in angles) {
      if (t < -1500 || t > 1500) continue;
      final alpha = _stdAngleDeg(t);
      final q = _quadrantOfStd(alpha);
      final correct = _quadrantLabel(q);
      final distractors = <String>{'제1사분면', '제2사분면', '제3사분면', '제4사분면', '축 위의 각'}
        ..remove(correct);
      items.add(
        _geoMc4(
          stem: '$t° 는 몇 사분면의 각인가? (축 위이면 “축 위의 각”)',
          correct: correct,
          explanation:
              '【사분면】\n'
              '$t = 360n + $alpha  →  α = $alpha°\n'
              '→ $correct',
          extras: _gaExtras(
            mode: 'quadrant',
            caption: '$t° → $correct',
            angleDeg: alpha,
            highlightQ: q == 0 ? null : q,
          ),
          distractors: distractors.toList(),
        ),
      );
    }
    // 서술 변형: “제2사분면인 것은?”
    items.add(
      _geoMc4(
        stem: '다음 중 제2사분면의 각은?',
        correct: '150°',
        explanation: '150° 는 90°~180° → 제2.',
        extras: _gaExtras(
          mode: 'quadrant',
          caption: '제2사분면',
          angleDeg: 150,
          highlightQ: 2,
        ),
        distractors: const ['30°', '200°', '300°', '90°'],
      ),
    );
    items.add(
      _geoMc4(
        stem: '다음 중 제3사분면의 각은?',
        correct: '−150°',
        explanation: '−150 → 210° → 제3.',
        extras: _gaExtras(
          mode: 'quadrant',
          caption: '−150° → 제3',
          angleDeg: 210,
          highlightQ: 3,
        ),
        distractors: const ['−30°', '120°', '300°', '−90°'],
      ),
    );
    items.add(
      _geoMc4(
        stem: '다음 중 축 위의 각은?',
        correct: '−450°',
        explanation: '−450 = 360×(−2) + 270 → −y축.',
        extras: _gaExtras(mode: 'quadrant', caption: '축 위', angleDeg: 270),
        distractors: const ['−30°', '100°', '200°', '−200°'],
      ),
    );
    return items;
  }

  /// H-GEO-63: α가 n사분면 → θ/m 의 사분면 (일반각 고려)
  List<MathProblem> _generalAngleQuadrant2Pool() {
    final e = _gaExtras;
    return [
      _geoMc4(
        stem: 'α 가 제2사분면의 각일 때, α/2 가 있을 수 있는 사분면을 모두 고르면?',
        correct: '제1, 제3',
        explanation:
            '【일반각】 α = 360k + β (90<β<180)\n'
            'α/2 = 180k + β/2,  45<β/2<90\n'
            '· k 짝수 → 제1사분면\n'
            '· k 홀수 → 180+(45~90) → 제3사분면',
        extras: e(
          mode: 'quadrant',
          caption: 'α∈Q2 → α/2 ∈ Q1 또는 Q3',
          angleDeg: 120,
          highlightQ: 2,
        ),
        distractors: const ['제2만', '제1만', '제1, 제2', '제2, 제4'],
      ),
      _geoMc4(
        stem: 'α 가 제3사분면의 각일 때, α/2 가 있을 수 있는 사분면은?',
        correct: '제2, 제4',
        explanation:
            'α = 360k + β (180<β<270)\n'
            'β/2 ∈ (90, 135)\n'
            '· k 짝 → 제2\n'
            '· k 홀 → 180+(90~135) ∈ (270,315) → 제4',
        extras: e(
          mode: 'quadrant',
          caption: 'α∈Q3 → α/2 ∈ Q2 또는 Q4',
          angleDeg: 210,
          highlightQ: 3,
        ),
        distractors: const ['제1, 제3', '제3만', '제1, 제2', '제4만'],
      ),
      _geoMc4(
        stem: 'α 가 제1사분면의 각일 때, α/2 가 있을 수 있는 사분면은?',
        correct: '제1, 제3',
        explanation:
            'α = 360k + β (0<β<90)\n'
            'β/2 ∈ (0, 45)\n'
            '· k 짝 → 제1\n'
            '· k 홀 → 180+(0~45) → 제3',
        extras: e(
          mode: 'quadrant',
          caption: 'α∈Q1 → α/2 ∈ Q1 또는 Q3',
          angleDeg: 60,
          highlightQ: 1,
        ),
        distractors: const ['제1만', '제2, 제4', '제1, 제2', '제4만'],
      ),
      _geoMc4(
        stem: 'α 가 제4사분면의 각일 때, α/2 가 있을 수 있는 사분면은?',
        correct: '제2, 제4',
        explanation:
            'α = 360k + β (270<β<360)\n'
            'β/2 ∈ (135, 180)\n'
            '· k 짝 → 제2\n'
            '· k 홀 → 180+(135~180)=(315~360) → 제4',
        extras: e(
          mode: 'quadrant',
          caption: 'α∈Q4 → α/2 ∈ Q2 또는 Q4',
          angleDeg: 300,
          highlightQ: 4,
        ),
        distractors: const ['제1, 제3', '제4만', '제1, 제2', '제3, 제4'],
      ),
      _geoMc4(
        stem: 'α 가 제2사분면의 각일 때, 다음 중 옳은 것은?',
        correct: 'α/2 는 제1 또는 제3 사분면에 있을 수 있다',
        explanation: '일반각 k의 짝·홀에 따라 제1·제3 모두 가능.',
        extras: e(
          mode: 'quadrant',
          caption: 'α/2 후보',
          angleDeg: 150,
          highlightQ: 2,
        ),
        distractors: const [
          'α/2 는 반드시 제1사분면',
          'α/2 는 반드시 제2사분면',
          'α/2 는 반드시 제4사분면',
          'α/2 는 항상 축 위',
        ],
      ),
      _geoMc4(
        stem: 'α 가 제2사분면의 각일 때 2α 가 있을 수 있는 사분면은?',
        correct: '제3, 제4',
        explanation:
            'α=360k+β, 90<β<180 → 2β ∈ (180,360)\n'
            '2α ≡ 2β (mod 360) → 제3 또는 제4.',
        extras: e(
          mode: 'quadrant',
          caption: '2α, α∈Q2',
          angleDeg: 120,
          highlightQ: 2,
        ),
        distractors: const ['제1, 제2', '제1만', '제2, 제3', '제1, 제4'],
      ),
      _geoMc4(
        stem: 'α 가 제3사분면의 각일 때 2α 가 있을 수 있는 사분면은?',
        correct: '제1, 제2',
        explanation:
            '180<β<270 → 2β ∈ (360,540) ≡ (0,180) (mod 360)\n'
            '→ 제1 또는 제2.',
        extras: e(
          mode: 'quadrant',
          caption: '2α, α∈Q3',
          angleDeg: 200,
          highlightQ: 3,
        ),
        distractors: const ['제3, 제4', '제2, 제3', '제1, 제4', '제3만'],
      ),
      _geoMc4(
        stem: 'α 가 제1사분면의 각일 때 2α 가 있을 수 있는 사분면은?',
        correct: '제1, 제2',
        explanation: '0<β<90 → 2β ∈ (0,180) → 제1 또는 제2.',
        extras: e(
          mode: 'quadrant',
          caption: '2α, α∈Q1',
          angleDeg: 40,
          highlightQ: 1,
        ),
        distractors: const ['제3, 제4', '제1만', '제2, 제3', '제4만'],
      ),
      _geoMc4(
        stem: 'α 가 제4사분면의 각일 때 2α 가 있을 수 있는 사분면은?',
        correct: '제3, 제4',
        explanation:
            '270<β<360 → 2β ∈ (540,720) ≡ (180,360)\n'
            '→ 제3 또는 제4.',
        extras: e(
          mode: 'quadrant',
          caption: '2α, α∈Q4',
          angleDeg: 300,
          highlightQ: 4,
        ),
        distractors: const ['제1, 제2', '제1, 제4', '제2, 제3', '제4만'],
      ),
      _geoMc4(
        stem: 'α 가 제2사분면의 각일 때, α/2 가 제1사분면이 되도록 하는 일반각 형태는?',
        correct: 'α = 360·(짝수) + β (90°<β<180°)',
        explanation: 'k 짝수일 때 α/2 = 180k + β/2 의 대표가 β/2∈(45,90) → 제1.',
        extras: e(mode: 'coterminal', caption: 'k 짝수 → Q1', angleDeg: 120),
        distractors: const [
          'α = 360·(홀수) + β 만 가능',
          '항상 불가능',
          'α = 180 + β 만 가능',
          'α 가 음수일 때만 가능',
        ],
      ),
      _geoMc4(
        stem: 'θ 가 제2사분면의 각일 때 θ/3 의 사분면에 대한 설명으로 옳은 것은?',
        correct: '여러 사분면이 가능하므로 일반각을 대입해 경우 나눈다',
        explanation:
            'θ=360k+β 를 3으로 나누면 k mod 3 에 따라\n'
            '대표각 구간이 달라져 사분면이 갈려.',
        extras: e(
          mode: 'quadrant',
          caption: 'θ/3 · 경우 나누기',
          angleDeg: 150,
          highlightQ: 2,
        ),
        distractors: const [
          '항상 제1사분면',
          '항상 제2사분면',
          '항상 축 위',
          '사분면을 정할 수 없다(정의 불가)',
        ],
      ),
      _geoMc4(
        stem: 'α 가 제2사분면일 때, 다음 중 α/2 가 될 수 없는 것은?',
        correct: '제2사분면의 각',
        explanation:
            'α/2 후보는 제1·제3 뿐.\n'
            '제2사분면은 나오지 않아.',
        extras: e(
          mode: 'quadrant',
          caption: 'α/2 ≠ Q2',
          angleDeg: 120,
          highlightQ: 2,
        ),
        distractors: const [
          '제1사분면의 각',
          '제3사분면의 각',
          '45° < 대표각 < 90° 인 각',
          '225° < 대표각 < 270° 인 각',
        ],
      ),
      _geoMc4(
        stem: 'α = 360°·k + 120° 이고 k 가 홀수일 때 α/2 의 대표각(0°~360°) 구간은?',
        correct: '225° < α/2 < 270° 쪽 (제3)',
        explanation:
            'α/2 = 180k + 60. k=2m+1 → 180(2m+1)+60 = 360m + 240.\n'
            '대표 240° (제3). β를 90~180으로 넓히면 225~270.',
        extras: e(
          mode: 'quadrant',
          caption: 'k 홀수 · α/2',
          angleDeg: 240,
          highlightQ: 3,
        ),
        distractors: const [
          '45° < α/2 < 90° 쪽 (제1)',
          '반드시 120°',
          '반드시 60°',
          '제4사분면',
        ],
      ),
      _geoMc4(
        stem: 'α 가 제1사분면의 각일 때, 다음 중 항상 옳은 것은?',
        correct: 'α/2 는 제1 또는 제3 사분면에 있다 (축 제외 가정)',
        explanation: '일반각 대입 결과 제1·제3만 가능.',
        extras: e(
          mode: 'quadrant',
          caption: 'α∈Q1',
          angleDeg: 50,
          highlightQ: 1,
        ),
        distractors: const [
          '2α 는 반드시 제1사분면',
          'α/2 는 반드시 제2사분면',
          'α 와 α/2 의 사분면은 항상 같다',
          'α/2 는 정의되지 않는다',
        ],
      ),
    ];
  }

  /// H-GEO-64: 다른 각 찾기
  List<MathProblem> _generalAngleFindOtherPool() {
    final items = <MathProblem>[];

    // 동경 같은 각 찾기
    final same = <(int, List<int>, int)>[
      (120, [480, -240, 840, -600], -240),
      (60, [420, -300, 780, -660], 420),
      (300, [660, -60, 1020, -420], -60),
      (210, [570, -150, 930, -510], -150),
      (45, [405, -315, 765, -675], 405),
      (-30, [330, 690, -390, 150], 330),
    ];
    for (final (base, opts, correctVal) in same) {
      final wrong = opts
          .where((e) => e != correctVal)
          .take(3)
          .map((e) => '$e°')
          .toList();
      items.add(
        _geoMc4(
          stem: '다음 중 $base° 와 동경이 같은 각은?',
          correct: '$correctVal°',
          explanation:
              '【동격】 차 = 360n.\n'
              '$correctVal − $base = ${correctVal - base} = 360×${(correctVal - base) ~/ 360}',
          extras: _gaExtras(
            mode: 'find',
            caption: '동경 일치',
            angleDeg: _stdAngleDeg(base),
            angle2: correctVal,
          ),
          distractors: wrong.isEmpty
              ? ['${base + 90}°', '${base + 180}°', '${-base}°']
              : wrong,
        ),
      );
    }

    // 0~360 양의 동격
    for (final t in [-150, -300, -45, -210, -400, 400, 500, 700, -500, 1000]) {
      final a = _stdAngleDeg(t);
      items.add(
        _geoMc4(
          stem: '$t° 와 동경이 같고 0° ≤ θ < 360° 인 각 θ 는?',
          correct: '$a°',
          explanation: '표준위치 각 α = $a°.',
          extras: _gaExtras(
            mode: 'find',
            caption: '$t° → $a°',
            angleDeg: a,
            angle2: t,
          ),
          distractors: [
            '${_stdAngleDeg(t + 90)}°',
            '${_stdAngleDeg(t + 180)}°',
            '${_stdAngleDeg(-t)}°',
            '${(a + 180) % 360}°',
          ],
        ),
      );
    }

    // 가장 작은 절댓값의 음의 동격 각
    for (final t in [60, 120, 200, 300, 45, 150, 240, 330]) {
      final neg = t - 360; // -300 ~ -30
      items.add(
        _geoMc4(
          stem: '동경이 $t° 인 각 중, 절댓값이 가장 작은 음의 각은?',
          correct: '$neg°',
          explanation:
              '양의 대표 $t°.\n'
              '같은 동경의 음각: $t − 360 = $neg°\n'
              '(더 빼면 절댓값 커짐).',
          extras: _gaExtras(
            mode: 'find',
            caption: '최소 |음각|',
            angleDeg: t,
            angle2: neg,
          ),
          distractors: [
            '${t - 720}°',
            '${-t}°',
            '${t - 180}°',
            '${-(360 - t)}°',
          ],
        ),
      );
    }

    // 동경이 반대 (180 차이)
    items.add(
      _geoMc4(
        stem: '다음 중 60° 와 동경이 일직선(서로 반대 방향)인 각은?',
        correct: '240°',
        explanation: '60 + 180 = 240. (차 = 180 + 360n)',
        extras: _gaExtras(
          mode: 'dual',
          caption: '반대 동경',
          angleDeg: 60,
          angle2: 240,
        ),
        distractors: const ['120°', '−60°', '300°', '420°'],
      ),
    );
    items.add(
      _geoMc4(
        stem: '다음 중 120° 와 동경이 반대 방향인 각은?',
        correct: '−60°',
        explanation:
            '120 + 180 = 300, 300 − 360 = −60.\n'
            '−60 와 120 의 차 = −180.',
        extras: _gaExtras(
          mode: 'dual',
          caption: '반대 동경',
          angleDeg: 120,
          angle2: -60,
        ),
        distractors: const ['−120°', '240°', '60°', '300°'],
      ),
    );

    // 시초선 대칭 (−θ)
    items.add(
      _geoMc4(
        stem: '70° 를 시초선(x축)에 대하여 대칭인 각(부호 반대)으로 나타낸 것은?',
        correct: '−70°',
        explanation: 'x축 대칭 → 부호 반전: −70°.',
        extras: _gaExtras(
          mode: 'dual',
          caption: 'x축 대칭',
          angleDeg: 70,
          angle2: -70,
        ),
        distractors: const ['70°', '110°', '250°', '−110°'],
      ),
    );
    items.add(
      _geoMc4(
        stem: '다음 중 −200° 와 동경이 같은 양의 각(0°~360°)은?',
        correct: '160°',
        explanation: '−200 + 360 = 160°.',
        extras: _gaExtras(
          mode: 'find',
          caption: '−200 → 160',
          angleDeg: 160,
          angle2: -200,
        ),
        distractors: const ['200°', '20°', '340°', '100°'],
      ),
    );
    items.add(
      _geoMc4(
        stem: '다음 중 옳지 않은 것은?',
        correct: '150° 와 −150° 는 동경이 같다',
        explanation:
            '150 와 −150 의 차 = 300 ≠ 360n.\n'
            '−150 의 대표는 210°.',
        extras: _gaExtras(
          mode: 'dual',
          caption: '동경 다름',
          angleDeg: 150,
          angle2: -150,
        ),
        distractors: const [
          '60° 와 420° 는 동경이 같다',
          '−30° 와 330° 는 동경이 같다',
          '90° 와 −270° 는 동경이 같다',
          '0° 와 360° 는 동경이 같다',
        ],
      ),
    );
    items.add(
      _geoMc4(
        stem: '각 −840° 와 동경이 같은 각으로 알맞은 것은?',
        correct: '−120°',
        explanation:
            '−840 = 360×(−3) + 240?  → 대표 확인:\n'
            '−840 ÷ 360: −840 + 3×360 = −840+1080=240 → 240°\n'
            '−120 + 360 = 240 → 동격.',
        extras: _gaExtras(
          mode: 'find',
          caption: '−840 ≡ −120',
          angleDeg: 240,
          angle2: -120,
        ),
        distractors: const ['120°', '−240°', '840°', '60°'],
      ),
    );
    items.add(
      _geoMc4(
        stem: '다음 중 양의 각이면서 300° 와 동경이 같은 것은?',
        correct: '660°',
        explanation: '300 + 360 = 660.',
        extras: _gaExtras(
          mode: 'coterminal',
          caption: '300 ≡ 660',
          angleDeg: 300,
          angle2: 660,
        ),
        distractors: const ['−60°', '120°', '−300°', '240°'],
      ),
    );
    items.add(
      _geoMc4(
        stem: '시초선에서 시계 방향으로 40° 회전한 각의 크기로 알맞은 것은?',
        correct: '−40°',
        explanation: '시계 방향 = 음의 각 → −40°.',
        extras: _gaExtras(mode: 'find', caption: '시계 = 음', angleDeg: -40),
        distractors: const ['40°', '320°', '−320°', '140°'],
      ),
    );
    items.add(
      _geoMc4(
        stem: '다음 중 반시계 방향으로 450° 회전과 동경이 같은 최소 양의 각은?',
        correct: '90°',
        explanation: '450 = 360 + 90 → 90°.',
        extras: _gaExtras(
          mode: 'find',
          caption: '450 → 90',
          angleDeg: 90,
          angle2: 450,
        ),
        distractors: const ['450°', '180°', '−90°', '270°'],
      ),
    );

    return items;
  }

  /// H-GEO-65: θ와 nθ — 범위·동경 일치·같은 직선·x/y축 대칭
  List<MathProblem> _generalAngleNthRelationPool() {
    final items = <MathProblem>[];

    // ── 조건식 암기·선택 ──
    items.addAll([
      _geoMc4(
        stem: 'θ 와 nθ 의 동경이 같을 때 성립하는 식은? (k는 정수, n≠1)',
        correct: '(n−1)θ = 360°·k',
        explanation:
            '【동경 일치】\n'
            'nθ = θ + 360k\n'
            '→ (n−1)θ = 360k.',
        extras: _gaExtras(
          mode: 'coterminal',
          caption: 'θ ≡ nθ',
          angleDeg: 120,
          angle2: 240,
        ),
        distractors: const [
          '(n+1)θ = 360°·k',
          '(n−1)θ = 180°·k',
          'nθ = 360°·k',
          '(n−1)θ = 90°·k',
        ],
      ),
      _geoMc4(
        stem: 'θ 와 nθ 가 같은 직선 위에 있을 때 성립하는 식은? (m은 정수, n≠1)',
        correct: '(n−1)θ = 180°·m',
        explanation:
            '【같은 직선】\n'
            'nθ = θ + 180m\n'
            '→ (n−1)θ = 180m.\n'
            '(m 짝: 동경 일치, m 홀: 반대 방향)',
        extras: _gaExtras(
          mode: 'dual',
          caption: '같은 직선',
          angleDeg: 90,
          angle2: 270,
        ),
        distractors: const [
          '(n−1)θ = 360°·m',
          '(n+1)θ = 180°·m',
          'nθ = θ + 90°·m',
          '(n−1)θ = 720°·m',
        ],
      ),
      _geoMc4(
        stem: 'nθ 가 θ 의 x축 대칭 동경일 때 성립하는 식은? (k는 정수)',
        correct: '(n+1)θ = 360°·k',
        explanation:
            '【x축 대칭】\n'
            'nθ = −θ + 360k\n'
            '→ (n+1)θ = 360k.',
        extras: _gaExtras(
          mode: 'dual',
          caption: 'x축 대칭',
          angleDeg: 60,
          angle2: -60,
        ),
        distractors: const [
          '(n−1)θ = 360°·k',
          '(n+1)θ = 180°·k',
          'nθ = θ + 360°·k',
          '(n+1)θ = 90°·k',
        ],
      ),
      _geoMc4(
        stem: 'nθ 가 θ 의 y축 대칭 방향일 때 알맞은 식은? (k는 정수)',
        correct: '(n+1)θ = 180°·(2k+1)',
        explanation:
            '【y축 대칭】\n'
            'nθ = 180 − θ + 360k\n'
            '→ (n+1)θ = 180(2k+1).',
        extras: _gaExtras(
          mode: 'dual',
          caption: 'y축 대칭',
          angleDeg: 60,
          angle2: 120,
        ),
        distractors: const [
          '(n−1)θ = 180°·(2k+1)',
          '(n+1)θ = 360°·k',
          'nθ = −θ + 180°·k',
          '(n+1)θ = 90°·(2k+1)',
        ],
      ),
    ]);

    // ── 동경 일치: θ 구하기 ──
    // n=2: θ=360k → [0,360) → 0°
    items.add(
      _geoMc4(
        stem: '0° ≤ θ < 360° 이고 θ 와 2θ 의 동경이 같을 때 θ 는?',
        correct: '0°',
        explanation:
            '【단계】\n'
            '① 2θ = θ + 360k\n'
            '② θ = 360k\n'
            '③ 범위 → k=0 만 → θ=0°',
        extras: _gaExtras(
          mode: 'coterminal',
          caption: 'θ≡2θ → 0°',
          angleDeg: 0,
          angle2: 0,
        ),
        distractors: const ['180°', '90°', '120°', '360°'],
      ),
    );
    // n=3: θ=180k → 0, 180
    items.add(
      _geoMc4(
        stem: '0° ≤ θ < 360° 이고 θ 와 3θ 의 동경이 같을 때 θ 를 모두 고르면?',
        correct: '0°, 180°',
        explanation:
            '① 3θ = θ + 360k → 2θ = 360k → θ = 180k\n'
            '② k=0,1 → 0°, 180°',
        extras: _gaExtras(
          mode: 'coterminal',
          caption: 'θ≡3θ',
          angleDeg: 180,
          angle2: 540,
        ),
        distractors: const ['0° 만', '90°, 270°', '0°, 120°, 240°', '180° 만'],
      ),
    );
    // n=4: θ=120k → 0, 120, 240
    items.add(
      _geoMc4(
        stem: '0° ≤ θ < 360° 이고 θ 와 4θ 의 동경이 같을 때 θ 의 개수는?',
        correct: '3',
        explanation:
            'θ = 360k/3 = 120k\n'
            'k=0,1,2 → 0°, 120°, 240° → 3개',
        extras: _gaExtras(
          mode: 'coterminal',
          caption: 'θ≡4θ · 3개',
          angleDeg: 120,
          angle2: 480,
        ),
        distractors: const ['1', '2', '4', '6'],
      ),
    );
    items.add(
      _geoMc4(
        stem: '0° ≤ θ < 360° 이고 θ 와 4θ 의 동경이 같을 때 θ 는?',
        correct: '0°, 120°, 240°',
        explanation: 'θ = 120k (k=0,1,2).',
        extras: _gaExtras(
          mode: 'coterminal',
          caption: '0·120·240',
          angleDeg: 120,
          angle2: 480,
        ),
        distractors: const [
          '0°, 180°',
          '0°, 90°, 180°, 270°',
          '60°, 180°, 300°',
          '0° 만',
        ],
      ),
    );
    // n=5: θ=90k → 0,90,180,270
    items.add(
      _geoMc4(
        stem: '0° ≤ θ < 360° 이고 θ 와 5θ 의 동경이 같을 때 θ 의 개수는?',
        correct: '4',
        explanation: 'θ = 360k/4 = 90k → k=0..3 → 4개.',
        extras: _gaExtras(
          mode: 'coterminal',
          caption: 'θ≡5θ · 4개',
          angleDeg: 90,
          angle2: 450,
        ),
        distractors: const ['2', '3', '5', '6'],
      ),
    );

    // ── 같은 직선 ──
    items.add(
      _geoMc4(
        stem: '0° ≤ θ < 360° 이고 θ 와 2θ 가 같은 직선 위에 있을 때 θ 는?',
        correct: '0°, 180°',
        explanation:
            '① 2θ = θ + 180m → θ = 180m\n'
            '② m=0,1 → 0°, 180°',
        extras: _gaExtras(
          mode: 'dual',
          caption: 'θ·2θ 같은 직선',
          angleDeg: 180,
          angle2: 360,
        ),
        distractors: const [
          '0° 만',
          '90°, 270°',
          '0°, 90°, 180°, 270°',
          '120°, 240°',
        ],
      ),
    );
    items.add(
      _geoMc4(
        stem: '0° ≤ θ < 360° 이고 θ 와 3θ 가 같은 직선 위에 있을 때 θ 의 개수는?',
        correct: '4',
        explanation:
            '2θ = 180m → θ = 90m\n'
            'm=0,1,2,3 → 4개',
        extras: _gaExtras(
          mode: 'dual',
          caption: 'θ·3θ 같은 직선',
          angleDeg: 90,
          angle2: 270,
        ),
        distractors: const ['2', '3', '6', '8'],
      ),
    );
    items.add(
      _geoMc4(
        stem: '0° ≤ θ < 360°, θ 와 3θ 가 같은 직선 위일 때 θ 를 모두 고르면?',
        correct: '0°, 90°, 180°, 270°',
        explanation: 'θ = 90m (m=0,1,2,3).',
        extras: _gaExtras(
          mode: 'dual',
          caption: '0·90·180·270',
          angleDeg: 90,
          angle2: 270,
        ),
        distractors: const [
          '0°, 180°',
          '0°, 120°, 240°',
          '45°, 135°, 225°, 315°',
          '90°, 270° 만',
        ],
      ),
    );
    items.add(
      _geoMc4(
        stem: 'θ 와 2θ 가 같은 직선 위에 있고 0° < θ < 180° 일 때 θ 는?',
        correct: '해 없음 (해당 없음)',
        explanation:
            'θ = 180m. 0° < θ < 180° 이면 가능한 정수 m 없음.\n'
            '(0, 180 은 끝점 미포함)',
        extras: _gaExtras(mode: 'dual', caption: '열린 구간 → 해 없음', angleDeg: 90),
        distractors: const ['90°', '45°', '60°', '0°'],
      ),
    );

    // ── x축 대칭 ──
    items.add(
      _geoMc4(
        stem: '0° ≤ θ < 360° 이고 2θ 가 θ 의 x축 대칭일 때 θ 는?',
        correct: '0°, 120°, 240°',
        explanation:
            '① 2θ = −θ + 360k\n'
            '② 3θ = 360k → θ = 120k\n'
            '③ k=0,1,2',
        extras: _gaExtras(
          mode: 'dual',
          caption: '2θ = x축대칭(θ)',
          angleDeg: 120,
          angle2: 240,
        ),
        distractors: const [
          '0°, 180°',
          '0°, 90°, 180°, 270°',
          '60°, 180°, 300°',
          '0° 만',
        ],
      ),
    );
    items.add(
      _geoMc4(
        stem: '0° ≤ θ < 360° 이고 3θ 가 θ 의 x축 대칭일 때 θ 의 개수는?',
        correct: '4',
        explanation: '4θ = 360k → θ = 90k → 4개.',
        extras: _gaExtras(
          mode: 'dual',
          caption: '3θ x축대칭 · 4개',
          angleDeg: 90,
          angle2: -90,
        ),
        distractors: const ['2', '3', '5', '6'],
      ),
    );
    items.add(
      _geoMc4(
        stem: '0° ≤ θ < 360°, 2θ 가 θ 의 x축 대칭일 때 θ 의 개수는?',
        correct: '3',
        explanation: 'θ = 120k (k=0,1,2) → 3개.',
        extras: _gaExtras(
          mode: 'dual',
          caption: '3개',
          angleDeg: 120,
          angle2: 240,
        ),
        distractors: const ['1', '2', '4', '6'],
      ),
    );
    items.add(
      _geoMc4(
        stem: 'θ = 120° 일 때 2θ 와 −θ 의 관계는? (동경 기준)',
        correct: '동경이 같다 (2θ ≡ −θ)',
        explanation:
            '2θ = 240°, −θ = −120° ≡ 240° (mod 360).\n'
            '→ x축 대칭 조건 성립 예.',
        extras: _gaExtras(
          mode: 'dual',
          caption: '240° ≡ −120°',
          angleDeg: 120,
          angle2: 240,
        ),
        distractors: const ['동경이 반대이다', '항상 성립하지 않는다', '같은 직선이 아니다', '2θ = θ'],
      ),
    );

    // ── y축 대칭 ──
    items.add(
      _geoMc4(
        stem: '0° ≤ θ < 360° 이고 2θ 가 θ 의 y축 대칭일 때 θ 는?',
        correct: '60°, 180°, 300°',
        explanation:
            '① 2θ = 180 − θ + 360k\n'
            '② 3θ = 180(2k+1) → θ = 60(2k+1)\n'
            '③ k=0,1,2 → 60°, 180°, 300°',
        extras: _gaExtras(
          mode: 'dual',
          caption: 'y축 대칭',
          angleDeg: 60,
          angle2: 120,
        ),
        distractors: const [
          '0°, 120°, 240°',
          '90°, 270°',
          '0°, 180°',
          '45°, 135°, 225°',
        ],
      ),
    );
    items.add(
      _geoMc4(
        stem: '0° ≤ θ < 360°, 2θ 가 θ 의 y축 대칭일 때 θ 의 개수는?',
        correct: '3',
        explanation: 'θ = 60(2k+1) → 범위 안 3개.',
        extras: _gaExtras(
          mode: 'dual',
          caption: 'y축 · 3개',
          angleDeg: 60,
          angle2: 120,
        ),
        distractors: const ['1', '2', '4', '6'],
      ),
    );

    // ── 범위 제안·비교 ──
    items.add(
      _geoMc4(
        stem: 'θ 와 2θ 의 동경이 같을 때, 한 주기에서 해를 찾기 위해 흔히 제안하는 범위는?',
        correct: '0° ≤ θ < 360°',
        explanation:
            '동경 관계는 360° 주기이므로\n'
            '한 바퀴 구간 0° ≤ θ < 360° 를 쓰면 해를 빠짐없이 셀 수 있어.',
        extras: _gaExtras(mode: 'quadrant', caption: '한 주기 구간', angleDeg: 0),
        distractors: const [
          '0° ≤ θ ≤ 90° 만',
          'θ > 360° 만',
          '음수 각만',
          '범위 없이 k=0 만',
        ],
      ),
    );
    items.add(
      _geoMc4(
        stem: '다음 중 “동경이 같다”와 “같은 직선 위”의 관계로 옳은 것은?',
        correct: '동경 일치 ⊂ 같은 직선 (같은 직선이 더 넓은 조건)',
        explanation:
            '같은 직선: (n−1)θ=180m\n'
            '동경 일치: (n−1)θ=360k = 180·(짝수)\n'
            '→ 동경 일치는 같은 직선의 특수 경우.',
        extras: _gaExtras(
          mode: 'dual',
          caption: '포함 관계',
          angleDeg: 90,
          angle2: 270,
        ),
        distractors: const [
          '두 조건은 항상 같다',
          '같은 직선 ⊂ 동경 일치',
          '서로 완전히 배타적이다',
          '둘 다 (n+1)θ 식을 쓴다',
        ],
      ),
    );
    items.add(
      _geoMc4(
        stem: '0° ≤ θ < 360° 에서 θ≡3θ(동경) 인 해의 개수와 θ·3θ 같은 직선인 해의 개수를 비교하면?',
        correct: '동경 2개 < 같은 직선 4개',
        explanation:
            '동경: θ=180k → 2개\n'
            '직선: θ=90m → 4개',
        extras: _gaExtras(
          mode: 'coterminal',
          caption: '2개 vs 4개',
          angleDeg: 180,
        ),
        distractors: const ['둘 다 2개', '둘 다 4개', '동경 4개 > 직선 2개', '동경 0개'],
      ),
    );
    items.add(
      _geoMc4(
        stem: 'θ = 180°·k / (n−1) 꼴이 나오는 조건은?',
        correct: 'θ 와 nθ 가 같은 직선 위',
        explanation: '(n−1)θ = 180m → θ = 180m/(n−1).',
        extras: _gaExtras(mode: 'dual', caption: '180 배수 조건', angleDeg: 90),
        distractors: const ['x축 대칭', 'y축 대칭', '동경이 같을 때만 (360만 사용)', '항상 성립'],
      ),
    );
    items.add(
      _geoMc4(
        stem: '0° ≤ θ ≤ 360° (끝 포함) 이고 θ≡2θ 일 때 θ 의 개수는?',
        correct: '2',
        explanation:
            'θ=360k. k=0 → 0°, k=1 → 360°.\n'
            '끝 포함이면 2개. (보통 반개구간이면 1개)',
        extras: _gaExtras(
          mode: 'coterminal',
          caption: '0° 와 360°',
          angleDeg: 0,
        ),
        distractors: const ['1', '3', '0', '무한'],
      ),
    );
    items.add(
      _geoMc4(
        stem: '다음 중 풀이 순서로 가장 알맞은 것은?',
        correct: '조건식 → θ=…k 정리 → 범위에서 k 선택 → 검산',
        explanation: '일반각 응용 표준 4단계.',
        extras: _gaExtras(mode: 'quadrant', caption: '4단계', angleDeg: 45),
        distractors: const [
          '범위 추측 → 식 없이 답',
          '그래프만 보고 끝',
          'k=0 만 항상 대입',
          'n을 무시하고 θ=0',
        ],
      ),
    );
    items.add(
      _geoMc4(
        stem: '0° ≤ θ < 360°, n=2, x축 대칭 조건에서 θ=120° 를 검산하면?',
        correct: '2θ=240°, −θ+360=240° 로 일치',
        explanation: '검산으로 동경이 같음을 확인.',
        extras: _gaExtras(
          mode: 'dual',
          caption: '검산 120°',
          angleDeg: 120,
          angle2: 240,
        ),
        distractors: const [
          '2θ=120° 로 일치',
          '성립하지 않음',
          '2θ=−120° 만 가능',
          'θ=0 만 검산 가능',
        ],
      ),
    );
    items.add(
      _geoMc4(
        stem: '라디안으로 쓸 때, 동경 일치 조건 (n−1)θ = 360°·k 에 대응하는 식은?',
        correct: '(n−1)θ = 2π·k',
        explanation: '360° = 2π rad.',
        extras: _gaExtras(mode: 'coterminal', caption: '라디안', angleDeg: 0),
        distractors: const [
          '(n−1)θ = π·k',
          '(n−1)θ = π·k / 2',
          '(n+1)θ = 2π·k',
          'nθ = 2π',
        ],
      ),
    );
    items.add(
      _geoMc4(
        stem: '0° ≤ θ < 180° 이고 θ 와 3θ 의 동경이 같을 때 θ 는?',
        correct: '0°',
        explanation:
            'θ=180k. 0° ≤ θ < 180° → k=0 만 (0°).\n'
            'k=1 → 180° 는 미포함.',
        extras: _gaExtras(mode: 'coterminal', caption: '좁은 범위', angleDeg: 0),
        distractors: const ['0°, 180°', '90°', '60°', '해 없음'],
      ),
    );
    items.add(
      _geoMc4(
        stem: 'θ 와 2θ 가 동경이 같고, 동시에 x축 대칭도 만족하려면 (0°≤θ<360°)?',
        correct: 'θ = 0°',
        explanation:
            '동경: θ=360a\n'
            'x대칭: θ=120b\n'
            '교집합 in [0,360): 0° 만.\n'
            '(360 제외)',
        extras: _gaExtras(mode: 'coterminal', caption: '교집합 0°', angleDeg: 0),
        distractors: const ['0°, 120°, 240°', '0°, 180°', '120°, 240°', '해 없음'],
      ),
    );

    return items;
  }

  // ═══════ H-GEO-53: 상호관계·특수각 ═══════

  GeometryDiagramExtras _trigConceptExtras(String caption) =>
      _periodExtras(caption);

  List<MathProblem> _trigIdentitySpecialPool() {
    final e = _trigConceptExtras;
    return [
      _geoMc4(
        stem: '다음 중 항상 성립하는 식은?',
        correct: 'sin²θ + cos²θ = 1',
        explanation:
            '【상호관계】\n'
            'sin²θ + cos²θ = 1 은 기본 항등식.',
        extras: e('sin²+cos²=1'),
        distractors: const [
          'sin²θ − cos²θ = 1',
          'sin θ + cos θ = 1',
          'tan θ = cos θ / sin θ',
          'sin θ · cos θ = 1',
        ],
      ),
      _geoMc4(
        stem: 'sin 30° 의 값은?',
        correct: '1/2',
        explanation: '【특수각】 sin 30° = sin(π/6) = 1/2.',
        extras: e('sin 30°'),
        distractors: const ['√2/2', '√3/2', '1', '0'],
      ),
      _geoMc4(
        stem: 'cos(π/3) 의 값은?',
        correct: '1/2',
        explanation: '【특수각】 π/3=60°, cos 60°=1/2.',
        extras: e('cos π/3'),
        distractors: const ['√2/2', '√3/2', '0', '1'],
      ),
      _geoMc4(
        stem: 'tan 45° 의 값은?',
        correct: '1',
        explanation: '【특수각】 tan 45° = tan(π/4) = 1.',
        extras: e('tan 45°'),
        distractors: const ['0', '√3', '1/√3', '√2/2'],
      ),
      _geoMc4(
        stem: 'sin(π/4) 의 값은?',
        correct: '√2/2',
        explanation: '【특수각】 sin(π/4) = √2/2.',
        extras: e('sin π/4'),
        distractors: const ['1/2', '√3/2', '1', '0'],
      ),
      _geoMc4(
        stem: 'sin θ = 3/5 이고 θ가 예각일 때 cos θ 는?',
        correct: '4/5',
        explanation:
            '【상호관계】\n'
            'cos²θ = 1 − (3/5)² = 16/25 → cos θ = 4/5.',
        extras: e('sin→cos'),
        distractors: const ['3/4', '5/3', '5/4', '3/5'],
      ),
      _geoMc4(
        stem: 'sin θ = 3/5, cos θ = 4/5 일 때 tan θ 는?',
        correct: '3/4',
        explanation: '【정의】 tan θ = sin/cos = (3/5)/(4/5) = 3/4.',
        extras: e('tan=sin/cos'),
        distractors: const ['4/3', '5/3', '5/4', '3/5'],
      ),
      _geoMc4(
        stem: '제2사분면에서 옳은 것은?',
        correct: 'sin > 0, cos < 0',
        explanation: '【사분면】 제2: sin+, cos−, tan−.',
        extras: e('제2사분면'),
        distractors: const [
          'sin < 0, cos > 0',
          'sin > 0, cos > 0',
          'sin < 0, cos < 0',
          'sin = 0, cos = 0',
        ],
      ),
      _geoMc4(
        stem: 'sin 150° 의 값은?',
        correct: '1/2',
        explanation:
            '【사분면·특수각】\n'
            '150°=π−30°, sin(π−θ)=sin θ → 1/2.',
        extras: e('sin 150°'),
        distractors: const ['−1/2', '√3/2', '−√3/2', '0'],
      ),
      _geoMc4(
        stem: 'cos 120° 의 값은?',
        correct: '−1/2',
        explanation:
            '【사분면·특수각】\n'
            '120°=π−60°, cos(π−θ)=−cos θ → −1/2.',
        extras: e('cos 120°'),
        distractors: const ['1/2', '√3/2', '−√3/2', '0'],
      ),
      _geoMc4(
        stem: 'tan(π/6) 의 값은?',
        correct: '1/√3',
        explanation: '【특수각】 tan(π/6)=tan 30°=1/√3.',
        extras: e('tan π/6'),
        distractors: const ['1', '√3', '√3/2', '√2/2'],
      ),
      _geoMc4(
        stem: 'sin²(π/3) + cos²(π/3) 의 값은?',
        correct: '1',
        explanation: '【상호관계】 sin²+cos²=1.',
        extras: e('항등식 검증'),
        distractors: const ['0', '1/2', '√3/2', '2'],
      ),
      _geoMc4(
        stem: '1 − cos²θ 와 같은 것은?',
        correct: 'sin²θ',
        explanation: '【변형】 1 − cos²θ = sin²θ.',
        extras: e('1−cos²'),
        distractors: const ['tan²θ', 'cos²θ', '1 + sin²θ', '−sin²θ'],
      ),
      _geoMc4(
        stem: '다음 중 틀린 것은?',
        correct: 'tan(π − θ) = tan θ',
        explanation: '【함정】 tan(π − θ) = −tan θ 이므로 해당 보기가 틀림.',
        extras: e('π−θ'),
        distractors: const [
          'sin(π − θ) = sin θ',
          'cos(π − θ) = −cos θ',
          'cos θ = sin(π/2 − θ)',
          'sin θ = cos(π/2 − θ)',
        ],
      ),
      _geoMc4(
        stem: '제4사분면에서 tan 의 부호는?',
        correct: '음(−)',
        explanation: '【사분면】 제4: sin−, cos+ → tan < 0.',
        extras: e('제4사분면'),
        distractors: const ['양(+)', '0', '정의 안 됨', '항상 1'],
      ),
      _geoMc4(
        stem: 'sin θ = 0 일 때 cos²θ 의 값은?',
        correct: '1',
        explanation: 'cos²θ = 1 − sin²θ = 1.',
        extras: e('sin=0'),
        distractors: const ['0', '1/2', '−1', '2'],
      ),
    ];
  }

  // ═══════ H-GEO-54: 삼각함수 방정식 ═══════

  List<MathProblem> _trigEquationPool() {
    final e = _trigConceptExtras;
    return [
      _geoMc4(
        stem: '0 ≤ x < 2π 에서 sin x = 1/2 의 해는?',
        correct: 'x = π/6, 5π/6',
        explanation:
            '【sin x = k】\n'
            '기준각 π/6, 2사분면 π−π/6=5π/6.',
        extras: e('sin x=1/2'),
        distractors: const [
          'x = π/6, 11π/6',
          'x = π/3, 2π/3',
          'x = π/2 만',
          'x = π/6 만',
        ],
      ),
      _geoMc4(
        stem: '0 ≤ x < 2π 에서 cos x = 1/2 의 해는?',
        correct: 'x = π/3, 5π/3',
        explanation:
            '【cos x = k】\n'
            '기준각 π/3, 4사분면 2π−π/3=5π/3.',
        extras: e('cos x=1/2'),
        distractors: const [
          'x = π/3, 2π/3',
          'x = π/6, 11π/6',
          'x = π/2, 3π/2',
          'x = π/3 만',
        ],
      ),
      _geoMc4(
        stem: '0 ≤ x < 2π 에서 tan x = 1 의 해는?',
        correct: 'x = π/4, 5π/4',
        explanation: '【tan x = k】 x = π/4 + nπ → π/4, 5π/4.',
        extras: e('tan x=1'),
        distractors: const [
          'x = π/4 만',
          'x = π/4, 3π/4',
          'x = π/2, 3π/2',
          'x = π/6, 7π/6',
        ],
      ),
      _geoMc4(
        stem: '0 ≤ x < 2π 에서 sin x = 0 의 해는?',
        correct: 'x = 0, π',
        explanation: '【sin x = 0】 x = nπ → 0, π.',
        extras: e('sin x=0'),
        distractors: const [
          'x = π/2, 3π/2',
          'x = 0 만',
          'x = π 만',
          'x = 0, π, 2π',
        ],
      ),
      _geoMc4(
        stem: '0 ≤ x < 2π 에서 cos x = 0 의 해는?',
        correct: 'x = π/2, 3π/2',
        explanation: '【cos x = 0】 x = π/2 + nπ.',
        extras: e('cos x=0'),
        distractors: const [
          'x = 0, π',
          'x = π/2 만',
          'x = π, 2π',
          'x = π/4, 5π/4',
        ],
      ),
      _geoMc4(
        stem: '2 sin x − 1 = 0 (0 ≤ x < 2π) 의 해는?',
        correct: 'x = π/6, 5π/6',
        explanation: '【변형】 sin x = 1/2 → π/6, 5π/6.',
        extras: e('2sin x=1'),
        distractors: const ['x = π/3, 2π/3', 'x = π/2', '해 없음', 'x = π/6 만'],
      ),
      _geoMc4(
        stem: 'sin x = cos x (0 ≤ x < 2π, cos x ≠ 0) 의 해는?',
        correct: 'x = π/4, 5π/4',
        explanation: '【변형】 tan x = 1 → π/4, 5π/4.',
        extras: e('sin=cos'),
        distractors: const [
          'x = π/4 만',
          'x = 3π/4, 7π/4',
          'x = π/2',
          'x = 0, π',
        ],
      ),
      _geoMc4(
        stem: 'sin x = 2 의 실수 해는?',
        correct: '해 없음',
        explanation: '【치역】 |sin x| ≤ 1 이므로 sin x = 2 는 해 없음.',
        extras: e('|sin|≤1'),
        distractors: const ['x = π/2', 'x = π', 'x = 0', 'x = 3π/2'],
      ),
      _geoMc4(
        stem: '0 ≤ x < 2π 에서 sin x = −1/2 의 해는?',
        correct: 'x = 7π/6, 11π/6',
        explanation:
            '【sin x = −k】\n'
            'π+π/6=7π/6, 2π−π/6=11π/6.',
        extras: e('sin x=−1/2'),
        distractors: const [
          'x = π/6, 5π/6',
          'x = 4π/3, 5π/3',
          'x = 3π/2 만',
          'x = 7π/6 만',
        ],
      ),
      _geoMc4(
        stem: '0 ≤ x < 2π 에서 cos x = −1/2 의 해는?',
        correct: 'x = 2π/3, 4π/3',
        explanation: '【cos x = −1/2】 2π/3, 4π/3.',
        extras: e('cos x=−1/2'),
        distractors: const [
          'x = π/3, 5π/3',
          'x = π/3, 2π/3',
          'x = π 만',
          'x = 2π/3 만',
        ],
      ),
      _geoMc4(
        stem: '0 ≤ x < 2π 에서 tan x = √3 의 해는?',
        correct: 'x = π/3, 4π/3',
        explanation: '【tan x = √3】 x = π/3 + nπ.',
        extras: e('tan x=√3'),
        distractors: const [
          'x = π/3 만',
          'x = π/6, 7π/6',
          'x = π/4, 5π/4',
          'x = π/2, 3π/2',
        ],
      ),
      _geoMc4(
        stem: 'sin²x = 1 (0 ≤ x < 2π) 의 해는?',
        correct: 'x = π/2, 3π/2',
        explanation: '【변형】 sin x = ±1 → π/2, 3π/2.',
        extras: e('sin²x=1'),
        distractors: const ['x = 0, π', 'x = π/2 만', 'x = π 만', 'x = 0, π/2'],
      ),
      _geoMc4(
        stem: '2 cos x + 1 = 0 (0 ≤ x < 2π) 의 해는?',
        correct: 'x = 2π/3, 4π/3',
        explanation: '【변형】 cos x = −1/2 → 2π/3, 4π/3.',
        extras: e('2cos x+1=0'),
        distractors: const [
          'x = π/3, 5π/3',
          'x = π/2, 3π/2',
          '해 없음',
          'x = π 만',
        ],
      ),
      _geoMc4(
        stem: '0 ≤ x < π 에서 tan x = 1 의 해의 개수는?',
        correct: '1개',
        explanation: '【구간】 π/4 + nπ 중 [0,π) → π/4 만.',
        extras: e('tan 구간'),
        distractors: const ['2개', '0개', '3개', '무한'],
      ),
      _geoMc4(
        stem: '삼각방정식 풀이 순서로 알맞은 것은?',
        correct: '기본형으로 변형 → 기준각 → 구간 내 모든 해',
        explanation:
            '【절차】\n'
            '변형 → 기준각·사분면 → 주기 확장 후 구간 교집합.',
        extras: e('풀이 순서'),
        distractors: const ['미분한다', '항상 x=0 만 본다', '부등호를 붙인다', '그래프만 그린다'],
      ),
      _geoMc4(
        stem: 'sin x = −1 (0 ≤ x < 2π) 의 해는?',
        correct: 'x = 3π/2',
        explanation: '【sin x = −1】 x = 3π/2 + 2nπ.',
        extras: e('sin x=−1'),
        distractors: const ['x = π/2', 'x = π', 'x = 0', 'x = π/2, 3π/2'],
      ),
    ];
  }

  // ═══════ H-GEO-55: 점·기울기 형태 ═══════
  List<MathProblem> _pointSlopeLinePool() => [
    _geoMc4(
      stem: '점 (1, 2)를 지나고 기울기가 3인 직선의 방정식은?',
      correct: 'y=3x−1',
      explanation:
          '【점·기울기 형태】\n'
          '점 (x₁,y₁), 기울기 m → y−y₁ = m(x−x₁)\n\n'
          'y−2 = 3(x−1)\n'
          'y−2 = 3x−3\n'
          'y = 3x−1\n\n'
          '검산: x=1 → y=2 ✓',
      extras: _perpExtras(
        type: 'eq',
        caption: '점 (1,2), m=3',
        m1: '3',
        b1: -1,
        m2: '3',
        b2Sample: -1,
        px: 1,
        py: 2,
      ),
      distractors: const ['y=3x+1', 'y=3x+2', 'y=x+2', 'y=2x−1'],
    ),
    _geoMc4(
      stem: '점 (0, −4)를 지나고 기울기가 −1/2 인 직선의 방정식은?',
      correct: 'y=−(1/2)x−4',
      explanation:
          'y절편이 이미 −4 (점이 y축 위).\n'
          'y = mx+b → y = −(1/2)x − 4.',
      extras: _perpExtras(
        type: 'eq',
        caption: '점 (0,−4), m=−1/2',
        m1: '-1/2',
        b1: -4,
        m2: '-1/2',
        b2Sample: -4,
        px: 0,
        py: -4,
      ),
      distractors: const ['y=−(1/2)x+4', 'y=(1/2)x−4', 'y=−2x−4', 'y=−(1/2)x'],
    ),
    _geoMc4(
      stem: '점 (−2, 5)를 지나고 기울기가 0인 직선의 방정식은?',
      correct: 'y=5',
      explanation:
          '기울기 0 → 수평선. 점의 y좌표가 그대로 식.\n'
          'y = 5.',
      extras: _perpExtras(
        type: 'eq',
        caption: '수평선 y=5',
        m1: '0',
        b1: 5,
        m2: '0',
        b2Sample: 5,
        px: -2,
        py: 5,
      ),
      distractors: const ['x=−2', 'y=−2', 'x=5', 'y=0'],
    ),
    _geoMc4(
      stem: '점 (3, −1)를 지나고 기울기가 2/3 인 직선의 방정식은? (표준형)',
      correct: 'y=(2/3)x−3',
      explanation:
          'y−(−1) = (2/3)(x−3)\n'
          'y+1 = (2/3)x − 2\n'
          'y = (2/3)x − 3.',
      extras: _perpExtras(
        type: 'eq',
        caption: '점 (3,−1), m=2/3',
        m1: '2/3',
        b1: -3,
        m2: '2/3',
        b2Sample: -3,
        px: 3,
        py: -1,
      ),
      distractors: const ['y=(2/3)x−1', 'y=(2/3)x+3', 'y=(3/2)x−3', 'y=2x−3'],
    ),
    _geoMc4(
      stem: '점 (4, 0)를 지나고 기울기가 −3인 직선의 방정식은?',
      correct: 'y=−3x+12',
      explanation:
          'y−0 = −3(x−4)\n'
          'y = −3x + 12.',
      extras: _perpExtras(
        type: 'eq',
        caption: '점 (4,0), m=−3',
        m1: '-3',
        b1: 12,
        m2: '-3',
        b2Sample: 12,
        px: 4,
        py: 0,
      ),
      distractors: const ['y=−3x−12', 'y=−3x+4', 'y=3x+12', 'y=−3x'],
    ),
    _geoMc4(
      stem: '점·기울기 형태 y−y₁=m(x−x₁) 에서 m의 의미로 알맞은 것은?',
      correct: '직선의 기울기',
      explanation:
          'm = 기울기 (x가 1 증가할 때 y의 변화량).\n'
          '(x₁,y₁)은 직선이 지나는 한 점.',
      extras: _perpExtras(
        type: 'slope',
        caption: '기울기 m의 의미',
        m1: '2',
        b1: 1,
        m2: '2',
        b2Sample: 1,
      ),
      distractors: const ['y절편', 'x절편', '두 점 사이 거리', '원의 반지름'],
    ),
  ];

  // ═══════ H-GEO-56: 두 점을 지나는 직선 ═══════
  List<MathProblem> _twoPointLinePool() => [
    _geoMc4(
      stem: '두 점 A(1, 2), B(3, 6)를 지나는 직선의 방정식은?',
      correct: 'y=2x',
      explanation:
          '【두 점 기울기】 m = (y₂−y₁)/(x₂−x₁)\n'
          'm = (6−2)/(3−1) = 4/2 = 2\n\n'
          '점 (1,2): y−2 = 2(x−1)\n'
          'y = 2x.',
      extras: _transformPointExtras(
        caption: 'A(1,2)·B(3,6)',
        x0: 1,
        y0: 2,
        x1: 3,
        y1: 6,
      ),
      distractors: const ['y=2x+1', 'y=x+1', 'y=3x−1', 'y=2x−2'],
    ),
    _geoMc4(
      stem: '두 점 (0, 3), (2, −1)를 지나는 직선의 기울기는?',
      correct: '−2',
      explanation: 'm = (−1−3)/(2−0) = (−4)/2 = −2.',
      extras: _transformPointExtras(
        caption: '(0,3)·(2,−1)',
        x0: 0,
        y0: 3,
        x1: 2,
        y1: -1,
      ),
      distractors: const ['2', '−1/2', '1/2', '−4'],
    ),
    _geoMc4(
      stem: '두 점 (−1, 4), (2, 4)를 지나는 직선의 방정식은?',
      correct: 'y=4',
      explanation:
          'y좌표가 같음 → 수평선 y=4.\n'
          'm = (4−4)/(2−(−1)) = 0.',
      extras: _transformPointExtras(
        caption: '수평 (−1,4)·(2,4)',
        x0: -1,
        y0: 4,
        x1: 2,
        y1: 4,
      ),
      distractors: const ['x=4', 'y=−1', 'x=2', 'y=x+4'],
    ),
    _geoMc4(
      stem: '두 점 (3, 1), (3, −5)를 지나는 직선의 방정식은?',
      correct: 'x=3',
      explanation:
          'x좌표가 같음 → 수직선 x=3.\n'
          '(기울기는 정의되지 않음)',
      extras: _transformPointExtras(
        caption: '수직 (3,1)·(3,−5)',
        x0: 3,
        y0: 1,
        x1: 3,
        y1: -5,
      ),
      distractors: const ['y=3', 'x=1', 'y=x+3', 'x=−3'],
    ),
    _geoMc4(
      stem: '두 점 A(−2, −1), B(4, 2)를 지나는 직선의 방정식은?',
      correct: 'y=(1/2)x',
      explanation:
          'm = (2−(−1))/(4−(−2)) = 3/6 = 1/2\n'
          'y−(−1) = (1/2)(x−(−2))\n'
          'y+1 = (1/2)x + 1\n'
          'y = (1/2)x.',
      extras: _transformPointExtras(
        caption: 'A(−2,−1)·B(4,2)',
        x0: -2,
        y0: -1,
        x1: 4,
        y1: 2,
      ),
      distractors: const ['y=(1/2)x+1', 'y=2x', 'y=(1/2)x−1', 'y=x/3'],
    ),
    _geoMc4(
      stem: '두 점 (1, −3), (−1, 5)를 지나는 직선의 방정식은?',
      correct: 'y=−4x+1',
      explanation:
          'm = (5−(−3))/(−1−1) = 8/(−2) = −4\n'
          'y−(−3) = −4(x−1)\n'
          'y+3 = −4x+4\n'
          'y = −4x+1.',
      extras: _transformPointExtras(
        caption: '(1,−3)·(−1,5)',
        x0: 1,
        y0: -3,
        x1: -1,
        y1: 5,
      ),
      distractors: const ['y=−4x−1', 'y=4x+1', 'y=−4x', 'y=−2x+1'],
    ),
  ];

  // ═══════ H-GEO-57: 일반형·표준형 ═══════
  List<MathProblem> _lineGeneralFormPool() => [
    _geoMc4(
      stem: '직선 2x−y+3=0 을 y=mx+b 꼴로 고치면?',
      correct: 'y=2x+3',
      explanation:
          '2x − y + 3 = 0\n'
          '−y = −2x − 3\n'
          'y = 2x + 3.',
      extras: _perpExtras(
        type: 'eq',
        caption: '2x−y+3=0',
        m1: '2',
        b1: 3,
        m2: '2',
        b2Sample: 3,
      ),
      distractors: const ['y=2x−3', 'y=−2x+3', 'y=x+3', 'y=2x'],
    ),
    _geoMc4(
      stem: '직선 y=−(3/2)x+1 을 ax+by+c=0 (a>0, 정수) 꼴로 쓰면?',
      correct: '3x+2y−2=0',
      explanation:
          'y = −(3/2)x + 1\n'
          '2y = −3x + 2\n'
          '3x + 2y − 2 = 0.',
      extras: _perpExtras(
        type: 'eq',
        caption: '일반형 변환',
        m1: '-3/2',
        b1: 1,
        m2: '-3/2',
        b2Sample: 1,
      ),
      distractors: const ['3x+2y+2=0', '3x−2y−2=0', '−3x+2y−2=0', '3x+2y=0'],
    ),
    _geoMc4(
      stem: '직선 x−2y+4=0 의 기울기는?',
      correct: '1/2',
      explanation:
          'x − 2y + 4 = 0 → 2y = x+4 → y = (1/2)x + 2\n'
          '기울기 m = 1/2.',
      extras: _perpExtras(
        type: 'slope',
        caption: 'x−2y+4=0',
        m1: '1/2',
        b1: 2,
        m2: '1/2',
        b2Sample: 2,
      ),
      distractors: const ['−1/2', '2', '−2', '1'],
    ),
    _geoMc4(
      stem: '직선 3x+4y−12=0 의 x절편은?',
      correct: '4',
      explanation:
          'x절편: y=0 → 3x=12 → x=4.\n'
          '(그래프가 x축과 만나는 점 (4, 0))',
      extras: _perpExtras(
        type: 'eq',
        caption: '3x+4y=12',
        m1: '-3/4',
        b1: 3,
        m2: '-3/4',
        b2Sample: 3,
        px: 4,
        py: 0,
      ),
      distractors: const ['3', '−4', '12', '0'],
    ),
    _geoMc4(
      stem: '직선 3x+4y−12=0 의 y절편은?',
      correct: '3',
      explanation: 'y절편: x=0 → 4y=12 → y=3.',
      extras: _perpExtras(
        type: 'eq',
        caption: 'y절편 (0,3)',
        m1: '-3/4',
        b1: 3,
        m2: '-3/4',
        b2Sample: 3,
        px: 0,
        py: 3,
      ),
      distractors: const ['4', '−3', '12', '0'],
    ),
    _geoMc4(
      stem: 'ax+by+c=0 에서 b≠0 일 때 기울기는?',
      correct: '−a/b',
      explanation:
          'by = −ax − c → y = (−a/b)x − c/b\n'
          '기울기 m = −a/b.',
      extras: _perpExtras(
        type: 'slope',
        caption: '일반형 → 기울기',
        m1: '-1',
        b1: 0,
        m2: '-1',
        b2Sample: 0,
      ),
      distractors: const ['a/b', '−b/a', 'b/a', '−c/b'],
    ),
  ];

  // ═══════ H-GEO-58: 두 직선의 교점 ═══════
  List<MathProblem> _twoLinesIntersectionPool() => [
    _geoMc4(
      stem: '두 직선 y=x+1, y=−x+5 의 교점 좌표는?',
      correct: '(2, 3)',
      explanation:
          '【연립】\n'
          'x+1 = −x+5\n'
          '2x = 4 → x=2\n'
          'y=2+1=3\n'
          '교점 (2, 3).',
      extras: _perpExtras(
        type: 'eq',
        caption: 'y=x+1 과 y=−x+5',
        m1: '1',
        b1: 1,
        m2: '-1',
        b2Sample: 5,
        px: 2,
        py: 3,
      ),
      distractors: const ['(3, 2)', '(1, 2)', '(0, 1)', '(2, 5)'],
    ),
    _geoMc4(
      stem: '두 직선 2x+y=4, x−y=1 의 교점의 x좌표는?',
      correct: '5/3',
      explanation:
          '더하면 3x=5 → x=5/3\n'
          'y=4−2·(5/3)=4−10/3=2/3.',
      extras: _perpExtras(
        type: 'eq',
        caption: '2x+y=4, x−y=1',
        m1: '-2',
        b1: 4,
        m2: '1',
        b2Sample: -1,
        px: 2,
        py: 1,
      ),
      distractors: const ['1', '2', '5/2', '3'],
    ),
    _geoMc4(
      stem: '두 직선 y=2x−1, y=2x+3 의 교점은?',
      correct: '없다 (평행)',
      explanation: '기울기가 같고(둘 다 2) y절편이 다름 → 평행 → 교점 없음.',
      extras: _perpExtras(
        type: 'eq',
        caption: '평행 (m=2)',
        m1: '2',
        b1: -1,
        m2: '2',
        b2Sample: 3,
      ),
      distractors: const ['(0, −1)', '(1, 1)', '무수히 많음', '(0, 3)'],
    ),
    _geoMc4(
      stem: '두 직선 x+y=2, 2x+2y=4 의 교점은?',
      correct: '무수히 많음 (일치)',
      explanation: '둘째 식 = 첫째×2 → 같은 직선 → 모든 점이 교점.',
      extras: _perpExtras(
        type: 'eq',
        caption: '일치하는 직선',
        m1: '-1',
        b1: 2,
        m2: '-1',
        b2Sample: 2,
      ),
      distractors: const ['없다', '(1, 1)만', '(2, 0)만', '(0, 2)만'],
    ),
    _geoMc4(
      stem: 'y=−x+4 와 x축의 교점 좌표는?',
      correct: '(4, 0)',
      explanation: 'x축: y=0 → 0=−x+4 → x=4 → (4, 0).',
      extras: _perpExtras(
        type: 'eq',
        caption: 'x축 교점',
        m1: '-1',
        b1: 4,
        m2: '0',
        b2Sample: 0,
        px: 4,
        py: 0,
      ),
      distractors: const ['(0, 4)', '(−4, 0)', '(4, 4)', '(0, 0)'],
    ),
    _geoMc4(
      stem: '직선 3x−y+1=0 과 y축의 교점 좌표는?',
      correct: '(0, 1)',
      explanation: 'y축: x=0 → −y+1=0 → y=1 → (0, 1).',
      extras: _perpExtras(
        type: 'eq',
        caption: 'y축 교점',
        m1: '3',
        b1: 1,
        m2: '3',
        b2Sample: 1,
        px: 0,
        py: 1,
      ),
      distractors: const ['(1, 0)', '(0, −1)', '(−1/3, 0)', '(0, 0)'],
    ),
  ];

  // ═══════ H-GEO-59: 평행·수직 종합 ═══════
  List<MathProblem> _parallelPerpReviewPool() => [
    _geoMc4(
      stem: '두 직선 y=3x+1, y=3x−5 의 위치 관계는?',
      correct: '평행',
      explanation:
          '【평행】 기울기가 같고 y절편이 다르면 평행.\n'
          '둘 다 m=3, 절편 1과 −5 → 만나지 않음.',
      extras: _perpExtras(
        type: 'eq',
        caption: '평행',
        m1: '3',
        b1: 1,
        m2: '3',
        b2Sample: -5,
      ),
      distractors: const ['수직', '일치', '한 점에서 만남(평행 아님)', '꼬인 위치'],
    ),
    _geoMc4(
      stem: '직선 y=2x−1 에 수직인 직선의 기울기는?',
      correct: '−1/2',
      explanation: '수직 조건: m₁m₂=−1 → 2·m₂=−1 → m₂=−1/2.',
      extras: _perpExtras(
        type: 'slope',
        caption: '수직 기울기',
        m1: '2',
        b1: -1,
        m2: '-1/2',
        b2Sample: 0,
      ),
      distractors: const ['1/2', '2', '−2', '1'],
    ),
    _geoMc4(
      stem: '직선 y=−(1/3)x+2 에 평행하고 점 (0, 5)를 지나는 직선은?',
      correct: 'y=−(1/3)x+5',
      explanation:
          '평행 → 기울기 동일 m=−1/3.\n'
          '점 (0,5) → y절편 5 → y=−(1/3)x+5.',
      extras: _perpExtras(
        type: 'eq',
        caption: '평행 + 점 (0,5)',
        m1: '-1/3',
        b1: 2,
        m2: '-1/3',
        b2Sample: 5,
        px: 0,
        py: 5,
      ),
      distractors: const ['y=−(1/3)x+2', 'y=3x+5', 'y=(1/3)x+5', 'y=−3x+5'],
    ),
    _geoMc4(
      stem: '직선 2x+y−1=0 에 수직이고 원점을 지나는 직선의 방정식은?',
      correct: 'y=(1/2)x',
      explanation:
          '2x+y−1=0 → y=−2x+1 → m₁=−2\n'
          '수직 m₂=1/2, 원점 → y=(1/2)x.',
      extras: _perpExtras(
        type: 'eq',
        caption: '수직 + 원점',
        m1: '-2',
        b1: 1,
        m2: '1/2',
        b2Sample: 0,
        px: 0,
        py: 0,
      ),
      distractors: const ['y=−2x', 'y=2x', 'y=−(1/2)x', 'x=0'],
    ),
    _geoMc4(
      stem: '두 직선 y=mx+1, y=−2x+3 이 수직일 때 m의 값은?',
      correct: '1/2',
      explanation: 'm·(−2)=−1 → m=1/2.',
      extras: _perpExtras(
        type: 'slope',
        caption: '수직 조건',
        m1: '1/2',
        b1: 1,
        m2: '-2',
        b2Sample: 3,
      ),
      distractors: const ['−1/2', '2', '−2', '1'],
    ),
    _geoMc4(
      stem: '다음 중 서로 평행한 두 직선의 쌍은?',
      correct: 'y=2x+1 과 2x−y+5=0',
      explanation:
          '2x−y+5=0 → y=2x+5 → 기울기 2 (같음, 절편 다름) → 평행.\n'
          '나머지: 기울기 다르거나 수직.',
      extras: _perpExtras(
        type: 'eq',
        caption: '평행 판별',
        m1: '2',
        b1: 1,
        m2: '2',
        b2Sample: 5,
      ),
      distractors: const [
        'y=x 과 y=−x',
        'y=3x 과 y=−(1/3)x',
        'y=x+1 과 y=x+1',
        'x=1 과 y=1',
      ],
    ),
  ];

  // ═══════ H-GEO-60: 도형의 이동 종합 ═══════
  List<MathProblem> _transformReviewPool() => [
    _geoMc4(
      stem: '점 (2, −3)을 x축에 대하여 대칭이동한 점의 좌표는?',
      correct: '(2, 3)',
      explanation:
          '【x축 대칭】 (x, y) → (x, −y)\n'
          '(2, −3) → (2, 3).',
      extras: _transformPointExtras(
        caption: 'x축 대칭',
        x0: 2,
        y0: -3,
        x1: 2,
        y1: 3,
      ),
      distractors: const ['(−2, −3)', '(−2, 3)', '(3, −2)', '(2, −3)'],
    ),
    _geoMc4(
      stem: '점 (−1, 4)를 원점에 대하여 대칭이동한 뒤, x축 방향으로 2만큼 평행이동한 점의 좌표는?',
      correct: '(3, −4)',
      explanation:
          '① 원점 대칭: (−1,4) → (1, −4)\n'
          '② x축 +2: (1+2, −4) = (3, −4).',
      extras: _transformPointExtras(
        caption: '원점대칭 후 평행',
        x0: -1,
        y0: 4,
        x1: 3,
        y1: -4,
      ),
      distractors: const ['(1, −4)', '(−3, −4)', '(3, 4)', '(1, 4)'],
    ),
    _geoMc4(
      stem: '직선 y=2x−1 을 y축에 대하여 대칭이동한 직선의 방정식은?',
      correct: 'y=−2x−1',
      explanation:
          '【y축 대칭】 (x,y)→(−x,y) 즉 x를 −x로.\n'
          'y=2(−x)−1 = −2x−1.\n'
          '(또는 점 두 개 대칭 후 직선 구하기)',
      extras: _perpExtras(
        type: 'eq',
        caption: 'y축 대칭',
        m1: '2',
        b1: -1,
        m2: '-2',
        b2Sample: -1,
      ),
      distractors: const ['y=2x+1', 'y=−2x+1', 'y=2x−1', 'x=2y−1'],
    ),
    _geoMc4(
      stem: '원 (x−1)²+(y+2)²=4 를 x축 방향으로 3, y축 방향으로 −1 평행이동한 원의 중심은?',
      correct: '(4, −3)',
      explanation:
          '원래 중심 (1, −2).\n'
          '평행이동 ( +3, −1 ) → (1+3, −2−1)=(4, −3).\n'
          '반지름은 그대로 2.',
      extras: _circleExtras(
        type: 'standard',
        caption: '원 평행이동',
        cx: 4,
        cy: -3,
        r: 2,
      ),
      distractors: const ['(1, −2)', '(4, −1)', '(−2, −3)', '(3, −1)'],
    ),
    _geoMc4(
      stem: '점 (a, b)를 직선 y=x 에 대하여 대칭이동하면?',
      correct: '(b, a)',
      explanation:
          '【y=x 대칭】 x좌표와 y좌표를 바꾼다.\n'
          '(a, b) → (b, a).',
      extras: _transformPointExtras(
        caption: 'y=x 대칭',
        x0: 2,
        y0: 5,
        x1: 5,
        y1: 2,
      ),
      distractors: const ['(a, −b)', '(−a, b)', '(−b, −a)', '(b, −a)'],
    ),
    _geoMc4(
      stem: '다음 중 “평행이동만으로” 얻을 수 있는 것은?',
      correct: '원 (x−1)²+(y−2)²=9 의 중심을 (4, 5)로 옮긴 원',
      explanation:
          '평행이동은 모양·크기 유지, 위치만 이동.\n'
          '반지름 불변 원의 중심 이동 = 평행이동.\n'
          '대칭은 뒤집힘(평행이동만으로는 불가).',
      extras: _circleExtras(
        type: 'standard',
        caption: '평행이동 = 위치만',
        cx: 4,
        cy: 5,
        r: 3,
      ),
      distractors: const [
        '점 (1,2)의 x축 대칭점',
        'y=x 대칭으로 바꾼 직선',
        '원점 대칭 도형',
        '기울기 부호만 바꾼 직선',
      ],
    ),
  ];

  // ═══════ 빈출 보강 H-GEO-67~74 ═══════

  List<MathProblem> _trigAdditionFormulaPool() {
    final e = _trigConceptExtras;
    return [
      _geoMc4(
        stem: 'sin(α+β) 의 전개로 알맞은 것은?',
        correct: 'sin α cos β + cos α sin β',
        explanation: '【적용공식】 sin(α+β) = sinα cosβ + cosα sinβ',
        extras: e('덧셈정리 sin'),
        distractors: const [
          'sin α cos β − cos α sin β',
          'cos α cos β − sin α sin β',
          'cos α cos β + sin α sin β',
          'sin α + sin β',
        ],
      ),
      _geoMc4(
        stem: 'cos(α−β) 의 전개로 알맞은 것은?',
        correct: 'cos α cos β + sin α sin β',
        explanation: '【적용공식】 cos(α−β) = cosα cosβ + sinα sinβ',
        extras: e('덧셈정리 cos'),
        distractors: const [
          'cos α cos β − sin α sin β',
          'sin α cos β + cos α sin β',
          'sin α cos β − cos α sin β',
          'cos α − cos β',
        ],
      ),
      _geoMc4(
        stem: 'sin 75° = sin(45°+30°) 의 값은?',
        correct: '(√6 + √2)/4',
        explanation:
            'sin(45°+30°)=sin45 cos30 + cos45 sin30\n'
            '= (√2/2)(√3/2)+(√2/2)(1/2)=(√6+√2)/4',
        extras: e('sin 75°'),
        distractors: const ['(√6 − √2)/4', '(√3 + 1)/2', '√2/2', '(√3 + √2)/2'],
      ),
      _geoMc4(
        stem: 'cos 15° = cos(45°−30°) 의 값은?',
        correct: '(√6 + √2)/4',
        explanation:
            'cos(45°−30°)=cos45 cos30 + sin45 sin30\n'
            '=(√6+√2)/4',
        extras: e('cos 15°'),
        distractors: const ['(√6 − √2)/4', '√3/2', '1/2', '(√3 + 1)/4'],
      ),
      _geoMc4(
        stem: 'tan(α+β) = (tanα+tanβ) / □ 에서 □ 는? (정의될 때)',
        correct: '1 − tan α tan β',
        explanation: 'tan(α+β)=(tanα+tanβ)/(1−tanα tanβ)',
        extras: e('덧셈정리 tan'),
        distractors: const [
          '1 + tan α tan β',
          'tan α − tan β',
          '1 − tan α − tan β',
          'tan α tan β',
        ],
      ),
      _geoMc4(
        stem: 'sin(α−β) 의 전개로 알맞은 것은?',
        correct: 'sin α cos β − cos α sin β',
        explanation: 'sin(α−β)=sinα cosβ − cosα sinβ',
        extras: e('sin 차'),
        distractors: const [
          'sin α cos β + cos α sin β',
          'cos α cos β + sin α sin β',
          'cos α cos β − sin α sin β',
          'sin α − sin β',
        ],
      ),
    ];
  }

  List<MathProblem> _trigDoubleHalfAnglePool() {
    final e = _trigConceptExtras;
    return [
      _geoMc4(
        stem: 'sin 2θ 를 sin, cos 로 나타내면?',
        correct: '2 sin θ cos θ',
        explanation: '【배각】 sin 2θ = 2 sinθ cosθ',
        extras: e('sin 2θ'),
        distractors: const [
          'sin²θ − cos²θ',
          '2 cos²θ − 1',
          '1 − 2 sin²θ',
          'sin²θ + cos²θ',
        ],
      ),
      _geoMc4(
        stem: 'cos 2θ 와 같지 않은 것은?',
        correct: '2 sin θ cos θ',
        explanation:
            'cos 2θ = cos²θ−sin²θ = 2cos²θ−1 = 1−2sin²θ\n'
            '2sinθ cosθ 는 sin 2θ.',
        extras: e('cos 2θ'),
        distractors: const [
          'cos²θ − sin²θ',
          '2 cos²θ − 1',
          '1 − 2 sin²θ',
          'cos²θ − (1 − cos²θ)',
        ],
      ),
      _geoMc4(
        stem: 'cos θ = 3/5 (θ 예각)일 때 cos 2θ 의 값은?',
        correct: '−7/25',
        explanation: 'cos 2θ = 2cos²θ−1 = 2·9/25−1 = −7/25',
        extras: e('cos 2θ 대입'),
        distractors: const ['7/25', '24/25', '−24/25', '9/25'],
      ),
      _geoMc4(
        stem: 'sin²θ = (1 − cos 2θ)/2 는?',
        correct: '반각(거듭제곱 낮추기) 공식',
        explanation: 'sin², cos² 를 반각 형태로 바꿀 때 사용해.',
        extras: e('반각'),
        distractors: const ['덧셈정리', '사인법칙', '코사인법칙', '상호관계만'],
      ),
      _geoMc4(
        stem: 'tan 2θ 공식으로 알맞은 것은?',
        correct: '2 tan θ / (1 − tan² θ)',
        explanation: 'tan 2θ = 2t/(1−t²) (t=tanθ)',
        extras: e('tan 2θ'),
        distractors: const [
          '2 tan θ / (1 + tan² θ)',
          '(1 − tan² θ) / 2 tan θ',
          'tan² θ − 1',
          '2 tan θ',
        ],
      ),
      _geoMc4(
        stem: 'sin 2θ = 1 이고 0 < θ < π 일 때 θ 는?',
        correct: 'π/4',
        explanation: '2θ = π/2 → θ = π/4',
        extras: e('배각 해'),
        distractors: const ['π/2', 'π/6', 'π/3', 'π'],
      ),
    ];
  }

  List<MathProblem> _trigLinearComboPool() {
    final e = _trigConceptExtras;
    return [
      _geoMc4(
        stem: '√3 sin θ + cos θ 를 R sin(θ+α) 꼴로 쓸 때 R 은?',
        correct: '2',
        explanation: 'R = √(a²+b²) = √(3+1) = 2',
        extras: e('합성 R'),
        distractors: const ['√3', '1', '√2', '4'],
      ),
      _geoMc4(
        stem: 'sin θ + cos θ 의 최댓값은?',
        correct: '√2',
        explanation: '√2 sin(θ+π/4) 의 최댓값 √2',
        extras: e('합성 최대'),
        distractors: const ['1', '2', '√3', '1/√2'],
      ),
      _geoMc4(
        stem: 'sin θ + cos θ 의 최솟값은?',
        correct: '−√2',
        explanation: '범위 [−√2, √2]',
        extras: e('합성 최소'),
        distractors: const ['−1', '0', '−2', '√2'],
      ),
      _geoMc4(
        stem: '3 sin θ + 4 cos θ 의 최댓값은?',
        correct: '5',
        explanation: 'R=√(9+16)=5',
        extras: e('R=5'),
        distractors: const ['7', '4', '3', '√7'],
      ),
      _geoMc4(
        stem: 'a sin θ + b cos θ 합성에서 R 은?',
        correct: '√(a² + b²)',
        explanation: 'R sin(θ+α) 에서 R=√(a²+b²)',
        extras: e('합성 일반'),
        distractors: const ['a+b', 'a−b', 'ab', '|a|+|b|'],
      ),
      _geoMc4(
        stem: '√2 sin θ − √2 cos θ 의 최댓값은?',
        correct: '2',
        explanation: 'R=√(2+2)=2',
        extras: e('합성 예'),
        distractors: const ['√2', '1', '0', '4'],
      ),
    ];
  }

  List<MathProblem> _trigInequalityPool() {
    final e = _trigConceptExtras;
    return [
      _geoMc4(
        stem: '0 ≤ θ ≤ 2π 에서 sin θ ≥ 1/2 인 범위는?',
        correct: 'π/6 ≤ θ ≤ 5π/6',
        explanation: 'sin=1/2 인 각 π/6, 5π/6 사이',
        extras: e('sin 부등식'),
        distractors: const [
          '0 ≤ θ ≤ π/6',
          '5π/6 ≤ θ ≤ 2π',
          'π/3 ≤ θ ≤ 2π/3',
          'π ≤ θ ≤ 2π',
        ],
      ),
      _geoMc4(
        stem: '0° ≤ θ ≤ 360° 에서 cos θ ≤ 0 인 구간은?',
        correct: '90° ≤ θ ≤ 270°',
        explanation: 'cos≤0 은 제2·3사분면 (90°~270°)',
        extras: e('cos 부등식'),
        distractors: const [
          '0° ≤ θ ≤ 90°',
          '180° ≤ θ ≤ 360°',
          '0° ≤ θ ≤ 180°',
          '270° ≤ θ ≤ 360°',
        ],
      ),
      _geoMc4(
        stem: 'sin θ > 0 인 사분면은?',
        correct: '제1·제2사분면',
        explanation: '사인 양수: 1, 2사분면',
        extras: e('부호'),
        distractors: const ['제1·제4사분면', '제2·제3사분면', '제3·제4사분면', '제1사분면만'],
      ),
      _geoMc4(
        stem: '0 ≤ x ≤ 2π 에서 sin x = 0 인 x 의 개수는?',
        correct: '3',
        explanation: '0, π, 2π → 3개',
        extras: e('경계'),
        distractors: const ['1', '2', '4', '무한'],
      ),
      _geoMc4(
        stem: 'tan θ > 0 인 사분면은? (정의되는 곳)',
        correct: '제1·제3사분면',
        explanation: 'sin, cos 동부호 → 1, 3사분면',
        extras: e('tan 부호'),
        distractors: const ['제1·제2사분면', '제2·제4사분면', '제1사분면만', '모든 사분면'],
      ),
      _geoMc4(
        stem: '0 ≤ θ ≤ π 에서 cos θ ≥ √3/2 인 범위는?',
        correct: '0 ≤ θ ≤ π/6',
        explanation: 'cos θ=√3/2 → θ=π/6, cos 감소이므로 0~π/6',
        extras: e('cos 범위'),
        distractors: const [
          'π/6 ≤ θ ≤ π/2',
          'π/3 ≤ θ ≤ π',
          '0 ≤ θ ≤ π/3',
          'π/6 ≤ θ ≤ 5π/6',
        ],
      ),
    ];
  }

  List<MathProblem> _coordTriangleAreaPool() {
    final e = (String c) => GeometryDiagramExtras(
      kind: GeometryDiagramKind.coordinateDivision,
      labels: ['area', c],
      role: GeometryDiagramRole.scaffold,
    );
    return [
      _geoMc4(
        stem: 'A(0,0), B(4,0), C(0,6) 삼각형의 넓이는?',
        correct: '12',
        explanation: '밑변 4, 높이 6 → 1/2·4·6=12',
        extras: e('직각'),
        distractors: const ['10', '24', '8', '6'],
      ),
      _geoMc4(
        stem: 'A(1,1), B(5,1), C(1,4) 삼각형의 넓이는?',
        correct: '6',
        explanation: '밑변 4, 높이 3 → 1/2·4·3=6',
        extras: e('좌표'),
        distractors: const ['12', '7', '5', '8'],
      ),
      _geoMc4(
        stem: '신발끈 공식으로 구하는 것은?',
        correct: '좌표평면 위 다각형(삼각형)의 넓이',
        explanation: '1/2|Σ x_i y_{i+1} − Σ y_i x_{i+1}|',
        extras: e('신발끈'),
        distractors: const ['둘레', '외접원 반지름', '중점', '기울기'],
      ),
      _geoMc4(
        stem: 'A(0,0), B(2,0), C(1,3) 의 넓이는?',
        correct: '3',
        explanation: '1/2·2·3=3',
        extras: e('이등변'),
        distractors: const ['6', '2', '1.5', '4'],
      ),
      _geoMc4(
        stem: '세 점이 한 직선 위이면 삼각형 넓이는?',
        correct: '0',
        explanation: '공선점이면 넓이 0',
        extras: e('공선'),
        distractors: const ['1', '무한', '음수', '밑×높'],
      ),
      _geoMc4(
        stem: 'A(2,3), B(2,7), C(5,3) 넓이는?',
        correct: '6',
        explanation: '가로 3, 세로 4 → 1/2·3·4=6',
        extras: e('축평행'),
        distractors: const ['12', '7', '5', '9'],
      ),
    ];
  }

  List<MathProblem> _tangentLengthPool() {
    return [
      _geoMc4(
        stem: '원 x²+y²=25 밖의 점 (0,13)에서 접선의 길이는?',
        correct: '12',
        explanation: '√(d²−r²)=√(169−25)=12',
        extras: _circleExtras(
          type: 'standard',
          caption: '접선 길이',
          cx: 0,
          cy: 0,
          r: 5,
        ),
        distractors: const ['13', '5', '√194', '10'],
      ),
      _geoMc4(
        stem: '원 x²+y²=9 밖의 점 (5,0)에서 접선의 길이는?',
        correct: '4',
        explanation: '√(25−9)=4',
        extras: _circleExtras(
          type: 'standard',
          caption: '접선 길이',
          cx: 0,
          cy: 0,
          r: 3,
        ),
        distractors: const ['3', '5', '√34', '2'],
      ),
      _geoMc4(
        stem: '접선 길이 √(d²−r²) 에서 d 는?',
        correct: '중심과 외부 점 사이의 거리',
        explanation: 'd=중심에서 점까지, r=반지름',
        extras: _circleExtras(
          type: 'standard',
          caption: 'd,r',
          cx: 0,
          cy: 0,
          r: 1,
        ),
        distractors: const ['현의 길이', '둘레', '접점 x좌표', 'r²'],
      ),
      _geoMc4(
        stem: '원 (x−1)²+(y−2)²=4, 점 (1,6)에서 접선의 길이는?',
        correct: '2√3',
        explanation: 'd=4, r=2 → √(16−4)=2√3',
        extras: _circleExtras(
          type: 'standard',
          caption: '접선 길이',
          cx: 1,
          cy: 2,
          r: 2,
        ),
        distractors: const ['2', '4', '√20', '6'],
      ),
      _geoMc4(
        stem: '원 위의 점에서 그 원에 그은 접선의 길이는?',
        correct: '0',
        explanation: 'd=r 이면 0',
        extras: _circleExtras(
          type: 'standard',
          caption: '원 위',
          cx: 0,
          cy: 0,
          r: 1,
        ),
        distractors: const ['r', '2r', '무한', '1'],
      ),
      _geoMc4(
        stem: '원 x²+y²=r² 밖의 (x₁,y₁)에서 접선 길이의 제곱은?',
        correct: 'x₁² + y₁² − r²',
        explanation: 'd²−r² = x₁²+y₁²−r²',
        extras: _circleExtras(
          type: 'standard',
          caption: '길이²',
          cx: 0,
          cy: 0,
          r: 1,
        ),
        distractors: const ['x₁² + y₁² + r²', 'r² − x₁² − y₁²', '2r', 'x₁y₁'],
      ),
      _geoMc4(
        stem: '원 x²+y²=r² 위의 점 (x₁, y₁)에서의 접선 방정식은? (길이가 아님)',
        correct: 'x₁x+y₁y=r²',
        explanation: '원 위 접선 공식. 길이는 √(d²−r²)=0.',
        extras: _circleExtras(
          type: 'standard',
          caption: '원 위 접선',
          cx: 0,
          cy: 0,
          r: 5,
        ),
        distractors: const ['x₁x−y₁y=r²', '접선 길이 r', 'x+y=r', 'T²=SS₁'],
      ),
      _geoMc4(
        stem: '원 x²+y²=25 위의 (3, 4)에서의 접선은?',
        correct: '3x+4y=25',
        explanation: '원 위 → x₁x+y₁y=r² → 3x+4y=25.',
        extras: _circleExtras(
          type: 'standard',
          caption: '3x+4y=25',
          cx: 0,
          cy: 0,
          r: 5,
        ),
        distractors: const ['3x+4y=7', '접선 길이 0', 'x+y=5', '5x+5y=25'],
      ),
      _geoMc4(
        stem: '원 x²+y²=r² 밖의 (x₁, y₁)에서 그은 두 접선을 한 식(T²=SS₁)으로 쓰면?',
        correct: '(x₁x+y₁y−r²)²=(x²+y²−r²)(x₁²+y₁²−r²)',
        explanation: 'S=x²+y²−r², T=x₁x+y₁y−r², S₁=x₁²+y₁²−r² → T²=SS₁.',
        extras: _circleExtras(
          type: 'standard',
          caption: 'T²=SS₁',
          cx: 0,
          cy: 0,
          r: 3,
        ),
        distractors: const ['x₁x+y₁y=r²', 'x₁²+y₁²−r²', 'T=S', '√(x₁²+y₁²−r²)'],
      ),
    ];
  }

  List<MathProblem> _commonTangentPool() {
    return [
      _geoMc4(
        stem: '두 원이 서로 떨어져 있을 때 공통접선의 개수(일반)는?',
        correct: '4',
        explanation: '공통외접선 2 + 공통내접선 2 = 4',
        extras: _circleExtras(
          type: 'standard',
          caption: '4접선',
          cx: 0,
          cy: 0,
          r: 1,
        ),
        distractors: const ['2', '3', '1', '무한'],
      ),
      _geoMc4(
        stem: '두 원이 외접할 때 공통접선의 개수(일반)는?',
        correct: '3',
        explanation: '외접 시 보통 공통접선 3개',
        extras: _circleExtras(
          type: 'standard',
          caption: '외접',
          cx: 0,
          cy: 0,
          r: 2,
        ),
        distractors: const ['1', '2', '4', '0'],
      ),
      _geoMc4(
        stem: '두 원이 내접할 때 공통접선의 개수(일반)는?',
        correct: '2',
        explanation: '내접 시 보통 2개',
        extras: _circleExtras(
          type: 'standard',
          caption: '내접',
          cx: 0,
          cy: 0,
          r: 3,
        ),
        distractors: const ['4', '3', '1', '0'],
      ),
      _geoMc4(
        stem: '공통접선을 구할 때 쓰는 조건은?',
        correct: '중심에서 직선까지 거리 = 반지름',
        explanation: '접선 조건 d=r 을 각 원에 적용',
        extras: _circleExtras(
          type: 'standard',
          caption: 'd=r',
          cx: 0,
          cy: 0,
          r: 1,
        ),
        distractors: const ['넓이 합', '현의 중점만', '항상 y=0', 'D>0 만'],
      ),
      _geoMc4(
        stem: '한 원이 다른 원 내부에 있고 만나지 않으면 공통접선은?',
        correct: '0개 (또는 없음)',
        explanation: '한 원이 다른 원 안(만나지 않음)이면 공통접선 없음',
        extras: _circleExtras(
          type: 'standard',
          caption: '포함',
          cx: 0,
          cy: 0,
          r: 2,
        ),
        distractors: const ['4', '2', '1', '무한'],
      ),
      _geoMc4(
        stem: '공통외접선과 공통내접선의 차이는?',
        correct: '두 원이 접선의 같은 쪽에 있는지 여부',
        explanation: '외접선: 두 원이 같은 쪽, 내접선: 사이에 끼는 형태',
        extras: _circleExtras(
          type: 'standard',
          caption: '외/내',
          cx: 0,
          cy: 0,
          r: 1,
        ),
        distractors: const ['길이만 다름', '항상 개수 동일', '원의 넓이 차', '중심 거리와 무관'],
      ),
    ];
  }

  List<MathProblem> _chordEquationPool() {
    return [
      _geoMc4(
        stem: '원 x²+y²=r² 에서 중점이 (x₁,y₁)인 현의 방정식은?',
        correct: 'x₁x + y₁y = x₁² + y₁²',
        explanation:
            '【적용공식】 중점 (x₁,y₁) 인 현: x₁x+y₁y = x₁²+y₁²\n'
            '(점이 원 위이면 = r² 가 되어 접선과 같은 꼴)',
        extras: _circleExtras(
          type: 'standard',
          caption: '현의 방정식',
          cx: 0,
          cy: 0,
          r: 5,
        ),
        distractors: const [
          'x₁x + y₁y = r² (항상)',
          'x₁x − y₁y = 0',
          'x + y = x₁ + y₁',
          'y − y₁ = m(x − x₁) 만',
        ],
      ),
      _geoMc4(
        stem: '원 x²+y²=25 의 현 중 중점이 (3,4)인 현의 방정식은?',
        correct: '3x + 4y = 25',
        explanation: '3x+4y = 9+16 = 25',
        extras: _circleExtras(
          type: 'standard',
          caption: '중점 (3,4)',
          cx: 0,
          cy: 0,
          r: 5,
        ),
        distractors: const [
          '3x + 4y = 0',
          '3x − 4y = 25',
          'x + y = 5',
          '4x + 3y = 25',
        ],
      ),
      _geoMc4(
        stem: '원 x²+y²=r² 위의 점 (x₁,y₁)에서의 접선은?',
        correct: 'x₁x + y₁y = r²',
        explanation: '원 위 점이면 x₁²+y₁²=r² 이므로 접선 꼴',
        extras: _circleExtras(
          type: 'standard',
          caption: '접선',
          cx: 0,
          cy: 0,
          r: 1,
        ),
        distractors: const [
          'x₁x − y₁y = r²',
          'x² + y² = x₁² + y₁²',
          'x/x₁ + y/y₁ = 1',
          'y = x₁x + y₁',
        ],
      ),
      _geoMc4(
        stem: '현의 중점은 어디에 있나?',
        correct: '원 내부 (중심 포함)',
        explanation: '현의 중점은 항상 원판 내부',
        extras: _circleExtras(
          type: 'standard',
          caption: '중점',
          cx: 0,
          cy: 0,
          r: 2,
        ),
        distractors: const ['원 외부', '항상 원 위', '항상 원점', '접선 위'],
      ),
      _geoMc4(
        stem: '원 x²+y²=16, 중점 (0,2)인 현의 방정식은?',
        correct: 'y = 2',
        explanation: '0·x+2·y = 0+4 → 2y=4 → y=2',
        extras: _circleExtras(
          type: 'standard',
          caption: '현 y=2',
          cx: 0,
          cy: 0,
          r: 4,
        ),
        distractors: const ['y = 8', 'x = 0', 'x + y = 2', '2y = 16'],
      ),
      _geoMc4(
        stem: '현의 수직이등분선은 반드시 지나는 점은?',
        correct: '원의 중심',
        explanation: '현의 수직이등분선은 중심을 지남',
        extras: _circleExtras(
          type: 'standard',
          caption: '수직이등분선',
          cx: 0,
          cy: 0,
          r: 2,
        ),
        distractors: const ['원점 (항상)', '접점', '무한원점', '현의 끝점만'],
      ),
    ];
  }
}
