import 'dart:math';

import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_utils.dart';

class FunctionProblemGenerator {
  static const _gridMax = kFunctionGridMax;
  static const _plotGridMax = kFunctionPlotGridMax;

  List<MathProblem> generate(String levelId, int count) {
    return switch (levelId) {
      'H-FN-01' => _generatePlaneRegions(count),
      'H-FN-02' => _generatePlotPoints(count),
      'H-FN-03' => _generateProportionalSlope(count),
      'H-FN-04' => _generateSlopeRanking(count),
      'H-FN-05' => _generateLinearIdentify(count),
      'H-FN-06' => _generateSlopeWithIntercept(count),
      'H-FN-07' => _generateInterceptsFromEquation(count),
      'H-FN-08' => _generateSingleInterceptFromGraph(count),
      'H-FN-09' => _generateLinearFromTwoPoints(count),
      'H-FN-10' => _generateSlopeFromIntercepts(count),
      'H-FN-11' => _generateLinearFromIntercepts(count),
      _ => const [],
    };
  }

  List<MathProblem> _generatePlaneRegions(int count) {
    final rng = Random(levelIdSeed('H-FN-01'));
    final pool = List<PlaneRegion>.from(PlaneRegion.values)..shuffle(rng);
    final out = <MathProblem>[];
    while (out.length < count) {
      for (final region in pool) {
        if (out.length >= count) break;
        out.add(_planeRegionProblem(region));
      }
    }
    return out;
  }

  MathProblem _planeRegionProblem(PlaneRegion region) {
    return MathProblem(
      question: '${region.labelKo}을(를) 선택하세요.',
      answer: region.answerCode,
      explanation: '${region.labelKo} → ${region.answerCode}',
      functionExtras: FunctionProblemExtras(
        kind: FunctionQuizKind.planeRegion,
        region: region,
      ),
    );
  }

  List<MathProblem> _generatePlotPoints(int count) {
    final rng = Random(levelIdSeed('H-FN-02'));
    final seen = <String>{};
    final out = <MathProblem>[];
    while (out.length < count) {
      final x = rng.nextInt(_plotGridMax * 2 + 1) - _plotGridMax;
      final y = rng.nextInt(_plotGridMax * 2 + 1) - _plotGridMax;
      final point = GridPoint(x, y);
      if (!seen.add(point.answerCode)) continue;
      out.add(
        MathProblem(
          question: '좌표 (${point.x}, ${point.y})을(를) 좌표평면에 찍으세요.',
          answer: point.answerCode,
          explanation: '($x, $y) → ${point.answerCode}',
          functionExtras: FunctionProblemExtras(
            kind: FunctionQuizKind.plotPoint,
            targetPoint: point,
          ),
        ),
      );
    }
    return out;
  }

  List<MathProblem> _generateProportionalSlope(int count) {
    final rng = Random(levelIdSeed('H-FN-03'));
    const slopes = [
      (1, 1),
      (2, 1),
      (3, 2),
      (-2, 1),
      (-3, 2),
      (1, 2),
      (3, 1),
      (2, 3),
      (-1, 3),
    ];
    final out = <MathProblem>[];
    var index = 0;
    while (out.length < count) {
      final (num, den) = slopes[rng.nextInt(slopes.length)];
      final showHints = index < 5;
      final lattice = latticePointsOnLine(
        slopeNumerator: num,
        slopeDenominator: den,
        yIntercept: 0,
        gridMax: _gridMax,
      );
      if (lattice.length < 3) continue;
      final hintPair = pickDeltaHintPair(lattice);
      if (hintPair == null) continue;
      final (p1, p2) = hintPair;
      final dx = p2.x - p1.x;
      final dy = p2.y - p1.y;
      final answer = reducedFraction(num, den);
      out.add(
        MathProblem(
          question: '정비례 그래프(원점 지남)의 기울기를 구하세요.',
          answer: answer,
          explanation: '기울기 = Δy/Δx = $dy/$dx → $answer',
          functionExtras: FunctionProblemExtras(
            kind: FunctionQuizKind.slopeProportional,
            slopeNumerator: num,
            slopeDenominator: den,
            yIntercept: 0,
            hintPoint1: p1,
            hintPoint2: p2,
            showDeltaHints: showHints,
            latticePoints: lattice,
            showLatticeDots: !showHints,
            showPointCoordinates: showHints,
          ),
        ),
      );
      index++;
    }
    return out;
  }

  List<MathProblem> _generateSlopeRanking(int count) {
    final rng = Random(levelIdSeed('H-FN-04'));
    const slopePool = [
      (1, 1, 1),
      (2, 1, -2),
      (-1, 2, 3),
      (3, 2, 0),
      (-2, 3, 1),
      (1, 3, -1),
      (4, 3, 2),
      (-3, 4, -1),
      (5, 2, 0),
      (2, 5, 2),
    ];
    const criteria = SlopeRankCriterion.values;
    final out = <MathProblem>[];
    while (out.length < count) {
      final picked = <(int, int, int)>[];
      final usedSlopes = <String>{};
      while (picked.length < 5) {
        final cand = slopePool[rng.nextInt(slopePool.length)];
        final key = '${cand.$1}/${cand.$2}';
        if (!usedSlopes.add(key)) continue;
        picked.add(cand);
      }
      final lines = <GraphLineDescriptor>[];
      for (var i = 0; i < 5; i++) {
        final (num, den, b) = picked[i];
        lines.add(
          GraphLineDescriptor(
            index: i + 1,
            slopeNumerator: num,
            slopeDenominator: den,
            yIntercept: b,
          ),
        );
      }

      final criterion = criteria[out.length % criteria.length];
      final sorted = _sortLinesForSlopeRank(lines, criterion);
      final target = switch (criterion) {
        SlopeRankCriterion.signedRank => sorted[rng.nextInt(3) + 1],
        _ => sorted.first,
      };

      if (!_isUniqueSlopeRankTarget(lines, target, criterion)) continue;

      final rank = sorted.indexOf(target) + 1;
      final (questionLead, explanationLead) = switch (criterion) {
        SlopeRankCriterion.signedRank => (
            '좌표평면의 ①~⑤ 직선 중 기울기가 $rank번째로 큰 직선은?',
            '기울기 큰 순: ${sorted.map((l) => '①②③④⑤'[l.index - 1]).join(' > ')}\n'
                '→ $rank번째: ①②③④⑤'[target.index - 1],
          ),
        SlopeRankCriterion.absoluteLargest => (
            '좌표평면의 ①~⑤ 직선 중 기울기의 절대값이 가장 큰 직선은?',
            '|기울기| 큰 순: ${_sortedLabelOrder(lines, SlopeRankCriterion.absoluteLargest).join(' > ')}\n'
                '→ ①②③④⑤'[target.index - 1],
          ),
        SlopeRankCriterion.closestToXAxis => (
            '좌표평면의 ①~⑤ 직선 중 x축에 가장 가까운 직선은?',
            'x축에 가까운 순(|기울기| 작은 순): ${_sortedLabelOrder(lines, SlopeRankCriterion.closestToXAxis).join(' > ')}\n'
                '→ ①②③④⑤'[target.index - 1],
          ),
        SlopeRankCriterion.closestToYAxis => (
            '좌표평면의 ①~⑤ 직선 중 y축에 가장 가까운 직선은?',
            'y축에 가까운 순(|기울기| 큰 순): ${_sortedLabelOrder(lines, SlopeRankCriterion.closestToYAxis).join(' > ')}\n'
                '→ ①②③④⑤'[target.index - 1],
          ),
      };

      out.add(
        MathProblem(
          question: questionLead,
          answer: '${target.index}',
          explanation: explanationLead,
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
          SlopeRankCriterion.closestToYAxis =>
            compareAbsoluteSlopes(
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

  List<String> _sortedLabelOrder(
    List<GraphLineDescriptor> lines,
    SlopeRankCriterion criterion,
  ) =>
      _sortLinesForSlopeRank(lines, criterion)
          .map((l) => '①②③④⑤'[l.index - 1])
          .toList();

  bool _isUniqueSlopeRankTarget(
    List<GraphLineDescriptor> lines,
    GraphLineDescriptor target,
    SlopeRankCriterion criterion,
  ) {
    final sorted = _sortLinesForSlopeRank(lines, criterion);
    if (sorted.isEmpty) return false;
    if (criterion == SlopeRankCriterion.signedRank) {
      final rank = sorted.indexOf(target);
      if (rank <= 0 || rank >= sorted.length - 1) return false;
      final sameRank = sorted.where(
        (l) =>
            compareSlopes(
              l.slopeNumerator,
              l.slopeDenominator,
              target.slopeNumerator,
              target.slopeDenominator,
            ) ==
            0,
      );
      return sameRank.length == 1;
    }

    final best = sorted.first;
    final ties = sorted.where((l) {
      return switch (criterion) {
        SlopeRankCriterion.absoluteLargest ||
        SlopeRankCriterion.closestToYAxis =>
          compareAbsoluteSlopes(
                l.slopeNumerator,
                l.slopeDenominator,
                best.slopeNumerator,
                best.slopeDenominator,
              ) ==
              0,
        SlopeRankCriterion.closestToXAxis => compareAbsoluteSlopes(
            best.slopeNumerator,
            best.slopeDenominator,
            l.slopeNumerator,
            l.slopeDenominator,
          ) ==
          0,
        SlopeRankCriterion.signedRank => false,
      };
    });
    return ties.length == 1 && best.index == target.index;
  }

  List<MathProblem> _generateLinearIdentify(int count) {
    final rng = Random(levelIdSeed('H-FN-05'));
    final out = <MathProblem>[];
    var round = 0;
    while (out.length < count) {
      final problem = _linearIdentifyProblem(rng, round++);
      if (problem != null) out.add(problem);
    }
    return out;
  }

  MathProblem? _linearIdentifyProblem(Random rng, int round) {
    const groups = <_LinearIdentifyGroup>[
      _LinearIdentifyGroup(
        formula: '넓이 = 가로 × 세로',
        scenarios: [
          _LinearIdentifyScenario(
            assign: '넓이=x, 가로=y, 세로=10',
            equation: 'x = y×10 → y = x/10',
            linear: true,
            note: 'y = (1/10)x + 0',
          ),
          _LinearIdentifyScenario(
            assign: '넓이=10, 가로=x, 세로=y',
            equation: '10 = x×y',
            linear: false,
            note: 'xy = 10 → y = 10/x (반비례)',
          ),
          _LinearIdentifyScenario(
            assign: '넓이=x, 가로=y, 세로=y',
            equation: 'x = y×y',
            linear: false,
            note: 'x = y² → 이차 관계',
          ),
          _LinearIdentifyScenario(
            assign: '넓이=10, 가로=x, 세로=x',
            equation: '10 = x×x',
            linear: false,
            note: 'x² = 10 → 이차 관계',
          ),
        ],
      ),
      _LinearIdentifyGroup(
        formula: '거리 = 속력 × 시간',
        scenarios: [
          _LinearIdentifyScenario(
            assign: '거리=y, 속력=60, 시간=x',
            equation: 'y = 60×x',
            linear: true,
            note: 'y = 60x + 0',
          ),
          _LinearIdentifyScenario(
            assign: '거리=120, 속력=x, 시간=y',
            equation: '120 = x×y',
            linear: false,
            note: 'xy = 120 → y = 120/x (반비례)',
          ),
          _LinearIdentifyScenario(
            assign: '거리=x, 속력=y, 시간=y',
            equation: 'x = y×y',
            linear: false,
            note: 'x = y² → 이차 관계',
          ),
          _LinearIdentifyScenario(
            assign: '거리=50, 속력=x, 시간=x',
            equation: '50 = x×x',
            linear: false,
            note: 'x² = 50 → 이차 관계',
          ),
        ],
      ),
      _LinearIdentifyGroup(
        formula: '용질 = 농도 × 부피',
        scenarios: [
          _LinearIdentifyScenario(
            assign: '용질=x, 농도=y, 부피=5',
            equation: 'x = y×5 → y = x/5',
            linear: true,
            note: 'y = (1/5)x + 0',
          ),
          _LinearIdentifyScenario(
            assign: '용질=10, 농도=x, 부피=y',
            equation: '10 = x×y',
            linear: false,
            note: 'xy = 10 → y = 10/x (반비례)',
          ),
          _LinearIdentifyScenario(
            assign: '용질=x, 농도=y, 부피=y',
            equation: 'x = y×y',
            linear: false,
            note: 'x = y² → 이차 관계',
          ),
          _LinearIdentifyScenario(
            assign: '용질=10, 농도=x, 부피=x',
            equation: '10 = x×x',
            linear: false,
            note: 'x² = 10 → 이차 관계',
          ),
        ],
      ),
      _LinearIdentifyGroup(
        formula: '총액 = 단가 × 개수 + 배송비',
        scenarios: [
          _LinearIdentifyScenario(
            assign: '총액=y, 단가=500, 개수=x, 배송비=3000',
            equation: 'y = 500×x + 3000',
            linear: true,
            note: 'y = 500x + 3000',
          ),
          _LinearIdentifyScenario(
            assign: '총액=10000, 단가=x, 개수=y',
            equation: '10000 = x×y',
            linear: false,
            note: 'xy = 10000 → y = 10000/x (반비례)',
          ),
          _LinearIdentifyScenario(
            assign: '총액=y, 단가=x, 개수=x',
            equation: 'y = x×x',
            linear: false,
            note: 'y = x² → 이차 관계',
          ),
          _LinearIdentifyScenario(
            assign: '총액=10000, 단가=x, 개수=x',
            equation: '10000 = x×x',
            linear: false,
            note: 'x² = 10000 → 이차 관계',
          ),
        ],
      ),
      _LinearIdentifyGroup(
        formula: '무게 = 밀도 × 부피',
        scenarios: [
          _LinearIdentifyScenario(
            assign: '무게=y, 밀도=2, 부피=x',
            equation: 'y = 2×x',
            linear: true,
            note: 'y = 2x + 0',
          ),
          _LinearIdentifyScenario(
            assign: '무게=10, 밀도=x, 부피=y',
            equation: '10 = x×y',
            linear: false,
            note: 'xy = 10 → y = 10/x (반비례)',
          ),
          _LinearIdentifyScenario(
            assign: '무게=x, 밀도=y, 부피=y',
            equation: 'x = y×y',
            linear: false,
            note: 'x = y² → 이차 관계',
          ),
          _LinearIdentifyScenario(
            assign: '무게=20, 밀도=x, 부피=x',
            equation: '20 = x×x',
            linear: false,
            note: 'x² = 20 → 이차 관계',
          ),
        ],
      ),
      _LinearIdentifyGroup(
        formula: '남은 연료 = 초기량 − 시간당소모 × 시간',
        scenarios: [
          _LinearIdentifyScenario(
            assign: '남은 연료=y, 초기량=50, 시간당소모=2, 시간=x',
            equation: 'y = 50 − 2×x',
            linear: true,
            note: 'y = −2x + 50',
          ),
          _LinearIdentifyScenario(
            assign: '남은 연료=10, 초기량=x, 시간당소모=y, 시간=y',
            equation: '10 = x − y×y',
            linear: false,
            note: 'y² = x − 10 → y = √(x−10) (일차 아님)',
          ),
          _LinearIdentifyScenario(
            assign: '남은 연료=x, 초기량=50, 시간당소모=y, 시간=y',
            equation: 'x = 50 − y×y',
            linear: false,
            note: 'y² = 50 − x → y = √(50−x) (일차 아님)',
          ),
          _LinearIdentifyScenario(
            assign: '남은 연료=50, 초기량=x, 시간당소모=y, 시간=y',
            equation: '50 = x − y×y',
            linear: false,
            note: 'y² = x − 50 → y = √(x−50) (일차 아님)',
          ),
        ],
      ),
    ];

    final group = groups[round % groups.length];
    final linearPool =
        group.scenarios.where((s) => s.linear).toList(growable: false);
    final nonlinearPool =
        group.scenarios.where((s) => !s.linear).toList(growable: false);
    if (linearPool.isEmpty || nonlinearPool.length < 3) return null;

    final correct = linearPool[rng.nextInt(linearPool.length)];
    final wrongs = List<_LinearIdentifyScenario>.from(nonlinearPool)
      ..shuffle(rng);
    final options = [correct, wrongs[0], wrongs[1], wrongs[2]]..shuffle(rng);
    final correctIdx = options.indexOf(correct) + 1;

    final stem = StringBuffer(
      '【원래 공식】 ${group.formula}\n\n'
      'x, y만 변하고 나머지는 상수로 대입했을 때,\n'
      'y = ax + b 꼴의 일차함수가 되는 것은?\n'
      '(답: 번호 1~4)\n\n',
    );
    for (var i = 0; i < options.length; i++) {
      stem.writeln('${i + 1}. ${options[i].assign}');
    }

    final expl = StringBuffer('정답: $correctIdx. ${correct.assign}\n\n');
    expl.writeln('【공식】 ${group.formula}');
    expl.writeln('【대입】 ${correct.assign}');
    expl.writeln('【식】 ${correct.equation}');
    expl.writeln('→ ${correct.note} → 일차함수 ✓\n');
    for (var i = 0; i < options.length; i++) {
      if (i + 1 == correctIdx) continue;
      final opt = options[i];
      expl.writeln('【${i + 1}】 ${opt.assign}');
      expl.writeln('  【식】 ${opt.equation}');
      expl.writeln('  → ${opt.note} ✗\n');
    }

    return MathProblem(
      question: stem.toString().trim(),
      answer: '$correctIdx',
      explanation: expl.toString().trim(),
      functionExtras: const FunctionProblemExtras(
        kind: FunctionQuizKind.linearIdentify,
      ),
    );
  }

  List<MathProblem> _generateSlopeWithIntercept(int count) {
    final rng = Random(levelIdSeed('H-FN-06'));
    const slopes = [
      (1, 1),
      (2, 1),
      (3, 1),
      (-2, 1),
      (-3, 1),
      (1, 2),
      (3, 2),
      (2, 3),
      (1, 3),
      (1, 4),
      (3, 4),
      (-1, 2),
      (-2, 3),
      (4, 3),
      (5, 2),
    ];
    final out = <MathProblem>[];
    var index = 0;
    while (out.length < count) {
      final (num, den) = slopes[rng.nextInt(slopes.length)];
      final b = (rng.nextInt(4) + 1) * (rng.nextBool() ? 1 : -1);
      if (b == 0) continue;

      final showHints = index < 10;
      final lattice = latticePointsOnLine(
        slopeNumerator: num,
        slopeDenominator: den,
        yIntercept: b,
        gridMax: _gridMax,
      );
      if (lattice.length < 3) continue;

      final hintPair = pickDeltaHintPair(lattice);
      if (hintPair == null) continue;

      final (p1, p2) = hintPair;
      final dx = p2.x - p1.x;
      final dy = p2.y - p1.y;
      final hintText = showHints ? '\nx 증가량: $dx, y 증가량: $dy' : '';
      final answer = reducedFraction(num, den);

      out.add(
        MathProblem(
          question: '일차함수 그래프의 기울기를 구하세요.$hintText',
          answer: answer,
          explanation: '기울기 = Δy/Δx = $dy/$dx → $answer',
          functionExtras: FunctionProblemExtras(
            kind: FunctionQuizKind.slopeFromGraph,
            slopeNumerator: num,
            slopeDenominator: den,
            yIntercept: b,
            hintPoint1: p1,
            hintPoint2: p2,
            showDeltaHints: showHints,
            latticePoints: lattice,
            showLatticeDots: !showHints,
            showPointCoordinates: true,
          ),
        ),
      );
      index++;
    }
    return out;
  }

  List<MathProblem> _generateInterceptsFromEquation(int count) {
    final rng = Random(levelIdSeed('H-FN-07'));
    const slopes = [
      (1, 1),
      (2, 1),
      (3, 2),
      (-2, 1),
      (-3, 2),
      (1, 2),
      (3, 1),
    ];
    final out = <MathProblem>[];
    while (out.length < count) {
      final (num, den) = slopes[rng.nextInt(slopes.length)];
      final b = (rng.nextInt(5) + 1) * (rng.nextBool() ? 1 : -1);
      if (num == 0) continue;
      final xIntNum = -b * den;
      if (xIntNum % num != 0) continue;
      final xInt = xIntNum ~/ num;
      if (xInt.abs() > _gridMax || b.abs() > _gridMax) continue;

      final eq = 'y = ${_formatSlope(num, den)}x${_formatB(b)}';
      final askX = rng.nextBool();
      final label = askX ? 'x절편' : 'y절편';
      final answer = formatSingleInterceptAnswer(
        askX: askX,
        value: askX ? xInt : b,
      );
      out.add(
        MathProblem(
          question: '일차함수 $eq 의 $label을(를) 구하세요.',
          answer: answer,
          explanation: askX
              ? 'x절편: y=0 → 0=${_formatSlope(num, den)}x${_formatB(b)} → x=$xInt'
              : 'y절편: x=0 → y=$b',
          functionExtras: FunctionProblemExtras(
            kind: FunctionQuizKind.interceptFromEquation,
            slopeNumerator: num,
            slopeDenominator: den,
            yIntercept: b,
            askXIntercept: askX,
          ),
        ),
      );
    }
    return out;
  }

  List<MathProblem> _generateSingleInterceptFromGraph(int count) {
    final rng = Random(levelIdSeed('H-FN-08'));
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
    ];
    final out = <MathProblem>[];
    while (out.length < count) {
      final (num, den) = slopes[rng.nextInt(slopes.length)];
      final yInt = rng.nextInt(5) + 1;
      final sign = rng.nextBool() ? 1 : -1;
      final b = yInt * sign;
      if (num == 0) continue;

      final xIntNum = -b * den;
      if (xIntNum % num != 0) continue;
      final xInt = xIntNum ~/ num;
      if (xInt.abs() > _gridMax || b.abs() > _gridMax) continue;

      final askX = rng.nextBool();
      final answer = formatSingleInterceptAnswer(
        askX: askX,
        value: askX ? xInt : b,
      );
      final label = askX ? 'x절편' : 'y절편';
      out.add(
        MathProblem(
          question: '그래프의 $label을(를) 구하세요.',
          answer: answer,
          explanation: askX ? 'x절편 $xInt' : 'y절편 $b',
          functionExtras: FunctionProblemExtras(
            kind: FunctionQuizKind.lineInterceptSingle,
            slopeNumerator: num,
            slopeDenominator: den,
            yIntercept: b,
            askXIntercept: askX,
          ),
        ),
      );
    }
    return out;
  }

  List<MathProblem> _generateSlopeFromIntercepts(int count) =>
      _generateFromInterceptGraph('H-FN-10', count, askSlope: true);

  List<MathProblem> _generateLinearFromIntercepts(int count) =>
      _generateFromInterceptGraph('H-FN-11', count, askSlope: false);

  List<MathProblem> _generateFromInterceptGraph(
    String levelId,
    int count, {
    required bool askSlope,
  }) {
    final rng = Random(levelIdSeed(levelId));
    final out = <MathProblem>[];
    while (out.length < count) {
      final xInt = (rng.nextInt(5) + 2) * (rng.nextBool() ? 1 : -1);
      final yInt = (rng.nextInt(5) + 2) * (rng.nextBool() ? 1 : -1);
      if (xInt == 0 || yInt == 0) continue;
      if (xInt.abs() > _gridMax || yInt.abs() > _gridMax) continue;

      final slopeNum = -yInt;
      final slopeDen = xInt;
      final g = gcd(slopeNum.abs(), slopeDen.abs());
      final rNum = slopeNum ~/ g;
      final rDen = slopeDen ~/ g;
      final slope = reducedFraction(slopeNum, slopeDen);
      final pX = GridPoint(xInt, 0);
      final pY = GridPoint(0, yInt);

      if (askSlope) {
        out.add(
          MathProblem(
            question:
                '그래프에 x절편 ($xInt, 0)과 y절편 (0, $yInt)이 표시된 직선의 '
                '기울기를 구하세요.',
            answer: slope,
            explanation:
                '기울기 = (0−$yInt)/($xInt−0) = $slopeNum/$slopeDen → $slope',
            functionExtras: FunctionProblemExtras(
              kind: FunctionQuizKind.slopeFromIntercepts,
              slopeNumerator: rNum,
              slopeDenominator: rDen,
              yIntercept: yInt,
              xIntercept: xInt,
              hintPoint1: pX,
              hintPoint2: pY,
              showPointCoordinates: true,
            ),
          ),
        );
      } else {
        final answer = formatLinearEquationAnswer(slope, yInt);
        final slopeStep = slopeNum == rNum && slopeDen == rDen
            ? slope
            : '$slopeNum/$slopeDen = $slope';
        out.add(
          MathProblem(
            question:
                '그래프에 x절편 ($xInt, 0)과 y절편 (0, $yInt)이 표시된 '
                '일차함수 y=mx+b의 m, b를 구하세요.',
            answer: answer,
            explanation:
                '【간격 풀이】\n'
                '① x절편 ($xInt, 0), y절편 (0, $yInt)\n'
                '② m = (0−$yInt) ÷ ($xInt−0) = $slopeStep\n'
                '③ b = $yInt (y절편)\n'
                '④ y = ${_formatSlope(rNum, rDen)}x${_formatB(yInt)}',
            functionExtras: FunctionProblemExtras(
              kind: FunctionQuizKind.linearFromIntercepts,
              slopeNumerator: rNum,
              slopeDenominator: rDen,
              yIntercept: yInt,
              xIntercept: xInt,
              hintPoint1: pX,
              hintPoint2: pY,
              showPointCoordinates: true,
            ),
          ),
        );
      }
    }
    return out;
  }

  List<MathProblem> _generateLinearFromTwoPoints(int count) {
    final rng = Random(levelIdSeed('H-FN-09'));
    final out = <MathProblem>[];
    while (out.length < count) {
      final x1 = rng.nextInt(5) + 1;
      final y1 = rng.nextInt(5) + 1;
      final x2 = x1 + rng.nextInt(3) + 1;
      final slopeNum = rng.nextInt(4) + 1;
      final y2 = y1 + slopeNum * (x2 - x1);
      if (y2.abs() > _gridMax || x2 > _gridMax) continue;

      const den = 1;
      final num = slopeNum;
      final b = y1 - num * x1;
      final p1 = GridPoint(x1, y1);
      final p2 = GridPoint(x2, y2);
      final mText = reducedFraction(num, den);
      final correctEq = _formatLinearEquationDisplay(num, den, b);

      final options = _buildLinearEquationChoices(
        rng: rng,
        correctNum: num,
        correctDen: den,
        correctB: b,
      );
      if (options == null) continue;

      final correctIdx = options.indexOf(correctEq) + 1;
      final stem = StringBuffer(
        '그래프의 두 점을 지나는 일차함수 식을 고르세요.\n'
        '(답: 번호 1~5)\n\n',
      );
      for (var i = 0; i < options.length; i++) {
        stem.writeln('${i + 1}. ${options[i]}');
      }

      final explanation = '정답: $correctIdx. $correctEq\n\n'
          'm = (y₂−y₁)/(x₂−x₁) = ($y2−$y1)/($x2−$x1) = $mText\n'
          '($x1, $y1) 대입: $y1 = $mText×$x1 + b → b = $b';

      out.add(
        MathProblem(
          question: stem.toString().trim(),
          answer: '$correctIdx',
          explanation: explanation,
          functionExtras: FunctionProblemExtras(
            kind: FunctionQuizKind.linearFromTwoPoints,
            graphPoint1: p1,
            graphPoint2: p2,
            hintPoint1: p1,
            hintPoint2: p2,
            showPointCoordinates: true,
          ),
        ),
      );
    }
    return out;
  }

  List<String>? _buildLinearEquationChoices({
    required Random rng,
    required int correctNum,
    required int correctDen,
    required int correctB,
  }) {
    final correct = _formatLinearEquationDisplay(correctNum, correctDen, correctB);
    final seen = <String>{correct};
    final wrongs = <String>[];

    bool tryAdd(int num, int den, int b) {
      if (wrongs.length >= 4) return false;
      final eq = _formatLinearEquationDisplay(num, den, b);
      if (seen.contains(eq)) return false;
      seen.add(eq);
      wrongs.add(eq);
      return true;
    }

    for (final delta in [1, -1, 2, -2, 3, -3]) {
      tryAdd(correctNum + delta, correctDen, correctB);
      tryAdd(correctNum, correctDen, correctB + delta);
      tryAdd(correctNum + delta, correctDen, correctB + delta);
    }

    var guard = 0;
    while (wrongs.length < 4 && guard < 40) {
      guard++;
      tryAdd(
        correctNum + rng.nextInt(5) - 2,
        correctDen,
        correctB + rng.nextInt(7) - 3,
      );
    }
    if (wrongs.length < 4) return null;

    final options = [correct, ...wrongs.take(4)]..shuffle(rng);
    return options;
  }

  String _formatLinearEquationDisplay(int num, int den, int b) =>
      'y = ${_formatSlope(num, den)}x${_formatB(b)}';

  String _formatSlope(int num, int den) {
    if (den == 1) return num == 1 ? '' : '$num';
    if (num == 1) return '1/$den';
    if (num == -1) return '-1/$den';
    return '$num/$den';
  }

  String _formatB(int b) {
    if (b == 0) return '';
    return b > 0 ? '+$b' : '$b';
  }

  int levelIdSeed(String id) => id.codeUnits.fold(0, (a, b) => a + b);
}

class _LinearIdentifyScenario {
  const _LinearIdentifyScenario({
    required this.assign,
    required this.equation,
    required this.linear,
    required this.note,
  });

  final String assign;
  final String equation;
  final bool linear;
  final String note;
}

class _LinearIdentifyGroup {
  const _LinearIdentifyGroup({
    required this.formula,
    required this.scenarios,
  });

  final String formula;
  final List<_LinearIdentifyScenario> scenarios;
}
