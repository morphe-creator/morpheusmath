import 'dart:math';

import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/data/derivative_text_tidy.dart';
import 'package:morpheusmath/features/math_training/data/derivative_unit12_generators_p1.dart';
import 'package:morpheusmath/features/math_training/data/derivative_unit13_generators_p1.dart';
import 'package:morpheusmath/features/math_training/data/derivative_unit14_generators_p1.dart';
import 'package:morpheusmath/features/math_training/data/derivative_unit15_generators_p1.dart';
import 'package:morpheusmath/features/math_training/data/derivative_unit16_generators_p1.dart';
import 'package:morpheusmath/features/math_training/data/derivative_unit17_generators_p1.dart';
import 'package:morpheusmath/features/math_training/data/derivative_unit18_generators_p1.dart';
import 'package:morpheusmath/features/math_training/data/derivative_unit19_generators_p1.dart';
import 'package:morpheusmath/features/math_training/data/derivative_unit20_generators_p1.dart';
import 'package:morpheusmath/features/math_training/data/derivative_unit21_generators_p1.dart';
import 'package:morpheusmath/features/math_training/data/derivative_unit22_generators_p1.dart';
import 'package:morpheusmath/features/math_training/data/derivative_unit23_generators_p1.dart';

class _DerivativeRateModel {
  const _DerivativeRateModel({
    required this.id,
    required this.name,
    required this.curve,
    required this.comparisonCurve,
    required this.a,
    required this.b,
    required this.c,
    required this.fa,
    required this.fb,
    required this.fc,
    required this.mA,
    required this.mB,
    required this.mC,
    required this.shift,
  });

  final String id;
  final String name;
  final List<RateGraphPoint> curve;
  final List<RateGraphPoint> comparisonCurve;
  final double a;
  final double b;
  final double c;
  final double fa;
  final double fb;
  final double fc;
  final double mA;
  final double mB;
  final double mC;
  final int shift;

  double get secant => (fb - fa) / (b - a);

  GeometryDiagramExtras extras({required String flags}) =>
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.rateCompareGraph,
        labels: ['A', 'B', 'C', id, name],
        markedSides: ['derivativeRate', '$mA', '$mB', '$mC', flags, '$shift'],
        rateGraph: RateCompareGraphData(
          curve: curve,
          comparisonCurve: comparisonCurve,
          a: a,
          b: b,
          c: c,
          fa: fa,
          fb: fb,
          fc: fc,
        ),
      );
}

/// 신판 미분 P1의 파라미터 문항 생성기.
/// 각 유형은 값 계산·식 판정·오류 교정·개념 판정 등 서로 다른 발문을 섞는다.
abstract final class DerivativeGeneratorsP1 {
  static const supportedTypeIds = <String>{
    'd01_avg_rate',
    'd01_def_limit',
    'd01_graph_interp',
    'd01_zero_denom',
    'd01_const_cond',
    'd02_def_function',
    'd02_value_slope',
    'd02_derivative_graph',
    'd02_domain_points',
    'd03_judge',
    'd03_piece_const',
    'd03_abs_point',
    'd03_combo_view',
    'd03_fix_error',
    'd04_mark_approach',
    'd04_piece_flag',
    'd04_table_sufficiency',
    'd04_abs_poly_nd',
    'd04_piece_nd_points',
    'd05_secant_tangent',
    'd05_shift_invariance',
    'd05_info_sufficiency',
    'd05_rate_order',
    'd06_power_rule',
    'd06_fix_error',
    'd06_const_cond',
    'd06_many_factors',
    'd06_fraction_coeff',
    'd07_product_basic',
    'd07_fix_error',
    'd07_value_vs_rate',
    'd07_const_cond',
    'd07_square_form',
    'd07_expand_hard',
    'd07_limit_product',
    'd08_chain_value',
    'd08_power_form',
    'd08_table_chain',
    'd08_fix_error',
    'd08_power_product',
    'd08_limit_identity',
    'd09_tangent_basic',
    'd09_given_slope',
    'd09_parallel_perp',
    'd09_through_intercept',
    'd09_line_cond',
    'd09_two_curves',
    'd09_param_const',
    'd09_cross_vs_tangent',
    'd10_hypothesis',
    'd10_find_c',
    'd10_fix_error',
    'd10_mvt_inequality',
    'd10_aux_function',
    'd11_read_extremum',
    'd11_not_extremum',
    'd11_const_extremum',
    'd11_monotone_cond',
    'd11_no_extremum',
    'd11_product_extremum',
    ...DerivativeUnit12GeneratorsP1.supportedTypeIds,
    ...DerivativeUnit13GeneratorsP1.supportedTypeIds,
    ...DerivativeUnit14GeneratorsP1.supportedTypeIds,
    ...DerivativeUnit15GeneratorsP1.supportedTypeIds,
    ...DerivativeUnit16GeneratorsP1.supportedTypeIds,
    ...DerivativeUnit17GeneratorsP1.supportedTypeIds,
    ...DerivativeUnit18GeneratorsP1.supportedTypeIds,
    ...DerivativeUnit19GeneratorsP1.supportedTypeIds,
    ...DerivativeUnit20GeneratorsP1.supportedTypeIds,
    ...DerivativeUnit21GeneratorsP1.supportedTypeIds,
    ...DerivativeUnit22GeneratorsP1.supportedTypeIds,
    ...DerivativeUnit23GeneratorsP1.supportedTypeIds,
  };

  static List<MathProblem> generate({
    required String typeId,
    required int count,
    required Random random,
  }) {
    if (count <= 0 || !supportedTypeIds.contains(typeId)) return const [];
    final out = <MathProblem>[];
    final seen = <String>{};
    var guard = 0;
    while (out.length < count && guard < count * 80) {
      guard++;
      final raw = _one(typeId, random);
      if (raw == null) continue;
      // 표기 정리·채움 보기 대체·큰 분모 거르기를 한곳에서 처리한다.
      final problem = DerivativeTextTidy.problem(raw);
      if (problem == null) continue;
      // 발문·정답의 수는 두 자리 안팎(100 이하)으로 유지한다.
      if (DerivativeTextTidy.hasLargeNumber(problem)) continue;
      if (!seen.add(stemKey(problem.question))) continue;
      out.add(problem);
    }
    return out;
  }

  static String stemKey(String question) {
    final stem = <String>[];
    for (final line in question.split('\n')) {
      if (RegExp(r'^\d+\.\s').hasMatch(line)) break;
      stem.add(line.trim());
    }
    return stem.join(' ').replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static String askModeOf(String question) {
    var key = stemKey(question).replaceAll('−', '-');
    key = key.replaceAll(RegExp(r'-?\d+'), '#');
    key = key.replaceAll(RegExp(r'\([^)]*\)'), '()');
    return key.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static MathProblem? _one(String typeId, Random random) => switch (typeId) {
    'd01_avg_rate' => _averageRate(random),
    'd01_def_limit' => _definitionLimit(random),
    'd01_graph_interp' => _graphInterpretation(random),
    'd01_zero_denom' => _zeroDenominator(random),
    'd01_const_cond' => _constantCondition(random),
    'd02_def_function' => _derivativeDefinition(random),
    'd02_value_slope' => _valueSlopeDerivative(random),
    'd02_derivative_graph' => _derivativeGraph(random),
    'd02_domain_points' => _derivativeDomain(random),
    'd03_judge' => _continuityJudge(random),
    'd03_piece_const' => _piecewiseConstants(random),
    'd03_abs_point' => _absoluteDifferentiability(random),
    'd03_combo_view' => _combinationDifferentiability(random),
    'd03_fix_error' => _differentiabilityError(random),
    'd04_mark_approach' => _markAndApproach(random),
    'd04_piece_flag' => _piecewiseJudgment(random),
    'd04_table_sufficiency' => _tableSufficiency(random),
    'd04_abs_poly_nd' => _absolutePolynomialPoints(random),
    'd04_piece_nd_points' => _piecewiseNondifferentiablePoints(random),
    'd05_secant_tangent' => _secantTangentComparison(random),
    'd05_shift_invariance' => _shiftInvariance(random),
    'd05_info_sufficiency' => _rateInformationSufficiency(random),
    'd05_rate_order' => _rateOrder(random),
    'd06_power_rule' => _polynomialPowerRule(random),
    'd06_fix_error' => _polynomialErrorCorrection(random),
    'd06_const_cond' => _polynomialConstantCondition(random),
    'd06_many_factors' => _manyFactorDerivative(random),
    'd06_fraction_coeff' => _fractionCoefficientDerivative(random),
    'd07_product_basic' => _productBasic(random),
    'd07_fix_error' => _productErrorCorrection(random),
    'd07_value_vs_rate' => _productValueVsRate(random),
    'd07_const_cond' => _productConstantCondition(random),
    'd07_square_form' => _productSquareForm(random),
    'd07_expand_hard' => _productWithoutExpansion(random),
    'd07_limit_product' => _limitAndProduct(random),
    'd08_chain_value' => _chainValue(random),
    'd08_power_form' => _chainPowerForm(random),
    'd08_table_chain' => _chainTable(random),
    'd08_fix_error' => _chainErrorCorrection(random),
    'd08_power_product' => _chainPowerProduct(random),
    'd08_limit_identity' => _chainLimitIdentity(random),
    'd09_tangent_basic' => _tangentBasic(random),
    'd09_given_slope' => _tangentGivenSlope(random),
    'd09_parallel_perp' => _tangentParallelPerpendicular(random),
    'd09_through_intercept' => _tangentThroughPoint(random),
    'd09_line_cond' => _lineTangencyCondition(random),
    'd09_two_curves' => _twoCurvesTangency(random),
    'd09_param_const' => _tangentParameter(random),
    'd09_cross_vs_tangent' => _crossingVsTangent(random),
    'd10_hypothesis' => _theoremHypothesis(random),
    'd10_find_c' => _theoremFindC(random),
    'd10_fix_error' => _theoremErrorCorrection(random),
    'd10_mvt_inequality' => _meanValueInequality(random),
    'd10_aux_function' => _meanValueAuxiliary(random),
    'd11_read_extremum' => _readExtremum(random),
    'd11_not_extremum' => _notExtremum(random),
    'd11_const_extremum' => _constantExtremum(random),
    'd11_monotone_cond' => _monotoneCondition(random),
    'd11_no_extremum' => _noExtremumCondition(random),
    'd11_product_extremum' => _productExtremum(random),
    'd12c_coeff_change' ||
    'd12c_shape_discriminant' ||
    'd12c_derivative_graph' ||
    'd12c_inflection_symmetry' ||
    'd12c_coefficient_sign' => DerivativeUnit12GeneratorsP1.generate(
      typeId,
      random,
    ),
    'd13q_coeff_change' ||
    'd13q_shape_extrema' ||
    'd13q_derivative_graph' ||
    'd13q_symmetry' ||
    'd13q_coefficient_sign' => DerivativeUnit13GeneratorsP1.generate(
      typeId,
      random,
    ),
    'd12_k_roots' ||
    'd12_interval_roots' ||
    'd12_fix_multiplicity' ||
    'd12_line_intersect' ||
    'd12_sign_interval' => DerivativeUnit14GeneratorsP1.generate(
      typeId,
      random,
    ),
    'd13_closed_interval' ||
    'd13_all_x_ineq' ||
    'd13_solution_exists' ||
    'd13_application' ||
    'd13_letter_interval' ||
    'd13_half_range_ineq' => DerivativeUnit15GeneratorsP1.generate(
      typeId,
      random,
    ),
    'd14_one_point_values' ||
    'd14_direction_change' ||
    'd14_displacement_distance' ||
    'd14_table_motion' ||
    'd14_two_points' ||
    'd14_velocity_zero_cond' => DerivativeUnit16GeneratorsP1.generate(typeId, random),
    'd15_external_lines' ||
    'd15_point_condition' ||
    'd15_wrong_slope' ||
    'd15_quadrant_cond' => DerivativeUnit17GeneratorsP1.generate(typeId, random),
    'd16_slope_count' ||
    'd16_slope_through_point' ||
    'd16_point_count' ||
    'd16_derivative_only' => DerivativeUnit18GeneratorsP1.generate(typeId, random),
    'd17_system_restore' ||
    'd17_factor_restore' ||
    'd17_square_cond' ||
    'd17_abs_root_count' ||
    'd17_interval_extremum' ||
    'd17_min_slope_tangent' => DerivativeUnit19GeneratorsP1.generate(typeId, random),
    'd18_claim_range' ||
    'd18_guarantee' ||
    'd18_sign_combo' ||
    'd18_tangent_intercept' => DerivativeUnit20GeneratorsP1.generate(typeId, random),
    'd19_fix_formula' ||
    'd19_table_value' ||
    'd19_domain_cancel' ||
    'd19_const_cond' ||
    'd19_reciprocal_special' ||
    'd19_point_derivative' => DerivativeUnit21GeneratorsP1.generate(typeId, random),
    'src_u01' ||
    'src_u02' ||
    'src_u03' ||
    'src_u04' ||
    'src_u05' ||
    'src_u06' ||
    'src_u07' ||
    'src_u08' ||
    'src_u09' ||
    'src_u10' ||
    'src_u11' ||
    'src_u12' ||
    'src_u13' ||
    'src_u14' => _mockFrom(
      typeId,
      DerivativeUnit22GeneratorsP1.mockSources[typeId]!,
      random,
    ),
    'src_u15' ||
    'src_u16' ||
    'src_u17' ||
    'src_u18' ||
    'src_u19' ||
    'src_adv_u11' ||
    'src_adv_u13' => _mockFrom(
      typeId,
      DerivativeUnit23GeneratorsP1.mockSources[typeId]!,
      random,
    ),
    _ => null,
  };

  /// 통합 모의: 원천 유형 하나를 골라 생성한 뒤 유형 ID만 모의 유형으로 바꾼다.
  static MathProblem? _mockFrom(
    String mockType,
    List<String> sources,
    Random random,
  ) {
    final source = sources[random.nextInt(sources.length)];
    final problem = _one(source, random);
    if (problem == null) return null;
    return MathProblem(
      question: problem.question,
      answer: problem.answer,
      explanation: problem.explanation,
      hint: problem.hint,
      multipleChoiceGridLayout: problem.multipleChoiceGridLayout,
      practiceTypeId: mockType,
      functionExtras: problem.functionExtras,
      geometryExtras: problem.geometryExtras,
    );
  }

  static MathProblem _averageRate(Random random) {
    final mode = random.nextInt(4);
    final a = _nonZero(random, -3, 3);
    final b = -6 + random.nextInt(13);
    final c = -6 + random.nextInt(13);
    final p = -3 + random.nextInt(6);
    final q = p + 1 + random.nextInt(4);
    final rate = a * (p + q) + b;
    final function = _quadratic(a, b, c);
    if (mode == 0) {
      return _numberMc(
        typeId: 'd01_avg_rate',
        stem: '다항함수 f(x)=$function에서 x값이 $p에서 $q까지 변할 때 평균변화율은?',
        correct: rate,
        explanation: '(f($q)−f($p))/($q−$p)=$rate이므로 평균변화율은 $rate이다.',
      );
    }
    if (mode == 1) {
      final fixed = 10 + random.nextInt(21);
      final linear = 2 + random.nextInt(8);
      final from = 1 + random.nextInt(4);
      final to = from + 1 + random.nextInt(3);
      final answer = from + to + linear;
      return _numberMc(
        typeId: 'd01_avg_rate',
        stem:
            '제품 q개를 만드는 총비용이 C(q)=q²+${linear}q+$fixed천 원이다. 생산량이 $from개에서 $to개로 늘 때 제품 1개당 평균 비용 증가량은?',
        correct: answer,
        suffix: '천 원',
        explanation:
            '(C($to)−C($from))/($to−$from)=$answer이므로 제품 1개당 $answer천 원이다.',
      );
    }
    if (mode == 2) {
      final r = q + 1 + random.nextInt(3);
      final first = rate;
      final second = a * (q + r) + b;
      final relation = first == second
          ? '두 평균변화율은 같다.'
          : first < second
          ? '구간 [$p,$q]의 평균변화율이 구간 [$q,$r]보다 작다.'
          : '구간 [$p,$q]의 평균변화율이 구간 [$q,$r]보다 크다.';
      return _mc(
        typeId: 'd01_avg_rate',
        stem:
            '다항함수 f(x)=$function의 두 구간 [$p,$q], [$q,$r]에서 평균변화율을 비교한 설명으로 옳은 것은?',
        options: [
          relation,
          '두 구간의 길이가 다르면 평균변화율은 비교할 수 없다.',
          '끝점의 y값만 비교하면 평균변화율의 대소가 정해진다.',
          '두 구간에서 y값 변화량이 같으면 평균변화율도 항상 같다.',
          '평균변화율은 각 구간의 두 함수값을 더한 값이다.',
        ],
        explanation:
            '각 구간에서 (y값 변화량)/(x값 변화량)을 계산하면 각각 $first, $second이므로 $relation',
      );
    }
    final dx1 = 1 + random.nextInt(3);
    final dx2 = dx1 + 1 + random.nextInt(3);
    final dy = 2 * (1 + random.nextInt(5));
    return _mc(
      typeId: 'd01_avg_rate',
      stem:
          '두 구간의 y값 변화량은 모두 $dy이고 x값 변화량은 각각 $dx1, $dx2이다. 평균변화율에 대한 설명으로 옳은 것은?',
      options: [
        'x값 변화량이 다르므로 평균변화율은 서로 다르다.',
        'y값 변화량이 같으므로 평균변화율도 반드시 같다.',
        '두 평균변화율은 각각 ${dy + dx1}, ${dy + dx2}이다.',
        '평균변화율은 x값 변화량만으로 정해진다.',
        '평균변화율을 구하려면 두 y값을 더해야 한다.',
      ],
      explanation:
          '평균변화율은 y값 변화량을 x값 변화량으로 나눈 비이다. 분자가 같아도 분모 $dx1과 $dx2가 다르면 값은 달라진다.',
    );
  }

  static MathProblem _definitionLimit(Random random) {
    final mode = random.nextInt(4);
    final a = -3 + random.nextInt(7);
    final lead = _nonZero(random, -3, 3);
    final linear = -5 + random.nextInt(11);
    final slope = 2 * lead * a + linear;
    if (mode == 0) {
      return _numberMc(
        typeId: 'd01_def_limit',
        stem:
            '모든 실수에서 정의된 f(x)=${_quadratic(lead, linear, 0)}에 대하여 lim_{h→0}(f($a+h)−f($a))/h의 값은?',
        correct: slope,
        explanation:
            'f($a+h)−f($a)를 전개해 h로 나누면 h가 없는 항 $slope과 h의 배수만 남는다. h→0에서 값은 $slope이다.',
      );
    }
    if (mode == 1) {
      return _mc(
        typeId: 'd01_def_limit',
        stem: '함수 f의 x=$a에서의 미분계수 f′($a)를 나타내는 식으로 옳은 것은?',
        options: [
          'lim_{h→0}(f($a+h)−f($a))/h',
          'lim_{h→0}(f($a+h)+f($a))/h',
          'lim_{h→0}(f($a+h)−f($a))',
          'lim_{h→0}(f($a+h)−f($a))/($a+h)',
          'lim_{h→0}(f(h)−f($a))/h',
        ],
        explanation:
            'x값 변화량이 h이고 y값 변화량이 f($a+h)−f($a)이므로 그 비의 h→0 극한이 f′($a)이다.',
      );
    }
    if (mode == 2) {
      final p = 1 + random.nextInt(3);
      final q = 1 + random.nextInt(3);
      final m = _nonZero(random, -5, 5);
      final value = (p + q) * m;
      return _numberMc(
        typeId: 'd01_def_limit',
        stem:
            '함수 f가 x=$a에서 미분가능하고 f′($a)=$m이다. lim_{h→0}(f($a+${p}h)−f($a−${q}h))/h의 값은?',
        correct: value,
        explanation:
            'f($a)를 기준으로 두 차분을 나누면 각각 ${p}f′($a), −${q}f′($a)가 되고, 뒤 항을 빼므로 합은 ($p+$q)×$m=$value이다.',
      );
    }
    final scale = 2 + random.nextInt(3);
    return _mc(
      typeId: 'd01_def_limit',
      stem: '학생이 lim_{h→0}(f($a+${scale}h)−f($a))/h를 바로 f′($a)라고 했다. 올바른 수정은?',
      options: [
        '실제 x값 변화량이 ${scale}h이므로 극한은 ${scale}f′($a)이다.',
        '분모가 h이므로 언제나 f′($a)이다.',
        '분자에 ${scale}h가 있으므로 극한은 f′($a)/$scale이다.',
        'h=0을 먼저 대입하면 극한은 0이다.',
        '함숫값 f($a)를 모르므로 어떤 경우에도 계산할 수 없다.',
      ],
      explanation:
          '(f($a+${scale}h)−f($a))/h=$scale·(f($a+${scale}h)−f($a))/(${scale}h)이므로 극한은 ${scale}f′($a)이다.',
    );
  }

  static MathProblem _graphInterpretation(Random random) {
    final mode = random.nextInt(4);
    if (mode == 0) {
      final lead = _nonZero(random, -3, 3);
      final b = -4 + random.nextInt(9);
      final xs = <int>[
        -2 + random.nextInt(2),
        random.nextInt(2),
        2 + random.nextInt(2),
      ]..sort();
      final slopes = [for (final x in xs) 2 * lead * x + b];
      final order = lead > 0
          ? 'f′(${xs[0]})<f′(${xs[1]})<f′(${xs[2]})'
          : 'f′(${xs[2]})<f′(${xs[1]})<f′(${xs[0]})';
      return _mc(
        typeId: 'd01_graph_interp',
        stem:
            '포물선 f(x)=${_quadratic(lead, b, 0)} 위의 x=${xs.join(', ')}인 세 점에서 접선 기울기의 대소 관계로 옳은 것은?',
        options: [
          order,
          '세 점의 y값이 다르므로 접선 기울기는 비교할 수 없다.',
          '세 접선의 기울기는 항상 같다.',
          'f′(${xs[0]})=f′(${xs[2]})<f′(${xs[1]})',
          '접선 기울기의 대소는 x값의 절댓값 순서와 항상 같다.',
        ],
        explanation: '각 접선 기울기는 ${slopes.join(', ')}이다. 따라서 $order이다.',
      );
    }
    if (mode == 1) {
      final shift = -3 + random.nextInt(7);
      return _mc(
        typeId: 'd01_graph_interp',
        stem:
            '함수 f(x)=|x${_signed(-shift)}|의 그래프에서 x=$shift인 점에 대한 설명으로 옳은 것은?',
        options: [
          '왼쪽 기울기는 −1, 오른쪽 기울기는 1이므로 미분가능하지 않다.',
          '그래프가 이어져 있으므로 미분계수는 0이다.',
          '왼쪽과 오른쪽 기울기가 모두 1이다.',
          '함숫값이 0이므로 접선 기울기도 0이다.',
          '오른쪽 기울기만 존재하면 미분가능하다.',
        ],
        explanation: '뾰족점에서는 왼쪽과 오른쪽 평균변화율의 극한이 −1과 1로 다르므로 미분계수가 존재하지 않는다.',
      );
    }
    if (mode == 2) {
      final p = -3 + random.nextInt(5);
      final target = p + 2 + random.nextInt(5);
      final other = target - p;
      return _numberMc(
        typeId: 'd01_graph_interp',
        stem:
            'f(x)=x²에서 x=$p의 접선 기울기는 ${2 * p}이다. 구간 [$p,b]의 평균변화율이 $target일 때 b의 값은? 단, b>$p이다.',
        correct: other,
        explanation:
            '(b²−(${_fmt(p)})²)/(b−(${_fmt(p)}))=b${_signed(p)}=${_fmt(target)}이므로 b=${_fmt(other)}이다.',
      );
    }
    final y = 2 + random.nextInt(9);
    return _mc(
      typeId: 'd01_graph_interp',
      stem: '미분가능한 함수의 그래프 위 한 점의 y값은 $y이고, 그 점의 접선은 오른쪽으로 내려간다. 반드시 옳은 설명은?',
      options: [
        '그 점의 미분계수는 음수이다.',
        '그 점의 미분계수는 $y이다.',
        'y값이 양수이므로 미분계수도 양수이다.',
        '접선이 내려가므로 미분계수는 −$y이다.',
        'y값만 알면 미분계수의 정확한 크기를 정할 수 있다.',
      ],
      explanation: '미분계수는 점의 y값이 아니라 접선의 기울기이다. 오른쪽으로 내려가는 직선의 기울기는 음수이다.',
    );
  }

  static MathProblem _zeroDenominator(Random random) {
    final mode = random.nextInt(4);
    final a = _nonZero(random, -3, 3);
    final c = -6 + random.nextInt(13);
    final m = _nonZero(random, -5, 5);
    if (mode == 0) {
      return _numberMc(
        typeId: 'd01_zero_denom',
        stem:
            '다항함수 f가 lim_{x→${_fmt(a)}}(f(x)−(${_fmt(c)}))/(x−(${_fmt(a)}))=${_fmt(m)}을 만족할 때 f(${_fmt(a)})+f′(${_fmt(a)})의 값은?',
        correct: c + m,
        explanation:
            '분모가 0으로 가므로 f(${_fmt(a)})=${_fmt(c)}이고, 주어진 극한은 f′(${_fmt(a)})=${_fmt(m)}이다. 합은 ${_fmt(c + m)}이다.',
      );
    }
    if (mode == 1) {
      final derivative = 2 * a * m;
      return _mc(
        typeId: 'd01_zero_denom',
        stem:
            '다항함수 f가 lim_{x→${_fmt(a)}}(f(x)−(${_fmt(c)}))/(x²−${a * a})=${_fmt(m)}을 만족한다. (f(${_fmt(a)}), f′(${_fmt(a)}))로 옳은 것은?',
        options: [
          '($c, $derivative)',
          '($c, ${derivative + 1})',
          '(${c + 1}, $derivative)',
          '(${c - 1}, ${derivative - 1})',
          '(${c + 2}, ${derivative + 2})',
        ],
        explanation:
            'f(${_fmt(a)})=${_fmt(c)}이고 x²−${a * a}=(x−(${_fmt(a)}))(x${_signed(a)})이므로 f′(${_fmt(a)})/(2×(${_fmt(a)}))=${_fmt(m)}이다. 따라서 f′(${_fmt(a)})=${_fmt(derivative)}이다.',
      );
    }
    if (mode == 2) {
      return _mc(
        typeId: 'd01_zero_denom',
        stem:
            '학생이 lim_{x→${_fmt(a)}}(f(x)−(${_fmt(c)}))/(x−(${_fmt(a)}))=${_fmt(m)}에서 f′(${_fmt(a)})=${_fmt(m)}이지만 f(${_fmt(a)})는 알 수 없다고 했다. 다항함수 f에 대한 올바른 교정은?',
        options: [
          '극한이 유한하게 존재하므로 f($a)=$c이고 f′($a)=$m이다.',
          '분모가 0으로 가므로 극한은 언제나 0이다.',
          'f($a)=$m이고 f′($a)=$c이다.',
          'f($a)=0이지만 f′($a)는 정할 수 없다.',
          '다항함수에서도 연속성은 사용할 수 없다.',
        ],
        explanation:
            '분모가 0으로 갈 때 유한한 극한이 존재하려면 분자도 0으로 가야 한다. 다항함수는 연속이므로 f($a)=$c이다.',
      );
    }
    return _mc(
      typeId: 'd01_zero_denom',
      stem:
          '다항함수 f에 대하여 lim_{x→${_fmt(a)}}(f(x)−(${_fmt(c)}))/(x−(${_fmt(a)}))가 유한한 실수로 존재할 때 반드시 옳은 것은?',
      options: [
        'f($a)=$c이다.',
        'f′($a)=0이다.',
        'f($a)=${c + m}이다.',
        '분자는 0이 아닌 값으로 가까워진다.',
        '함수 f는 x=$a에서 불연속이다.',
      ],
      explanation:
          '분모가 0으로 가는데 몫의 극한이 유한하려면 분자도 0으로 가야 한다. 다항함수의 연속성으로 f($a)=$c이다.',
    );
  }

  static MathProblem _constantCondition(Random random) {
    final mode = random.nextInt(4);
    final a = -3 + random.nextInt(7);
    final c = -6 + random.nextInt(13);
    final m = _nonZero(random, -6, 6);
    final p = m - 2 * a;
    final q = c - a * a - p * a;
    final function = _quadratic(1, p, q);
    if (mode == 0) {
      return _numberMc(
        typeId: 'd01_const_cond',
        stem: 'f(x)=x²+px+q가 f($a)=$c, f′($a)=$m을 만족할 때 p+q의 값은?',
        correct: p + q,
        explanation:
            'f′($a)=2×$a+p=$m에서 p=$p이고, f($a)=$c에 대입하면 q=$q이다. 따라서 p+q=${p + q}이다.',
      );
    }
    if (mode == 1) {
      return _mc(
        typeId: 'd01_const_cond',
        stem: 'f(x)=x²+px+q가 f($a)=$c, f′($a)=$m을 만족한다. (p,q)로 옳은 것은?',
        options: [
          '($p,$q)',
          '(${p + 1},${q - a})',
          '(${p - 1},${q + a})',
          '(${p + 2},${q + 2})',
          '(${p + 3},${q - 2})',
        ],
        explanation: '미분계수 조건에서 p=$p를 먼저 구하고 함숫값 조건에 대입하면 q=$q이다.',
      );
    }
    if (mode == 2) {
      return _mc(
        typeId: 'd01_const_cond',
        stem: '다음 중 f($a)=$c이고 f′($a)=$m인 다항함수 f(x)=x²+px+q는?',
        options: [
          function,
          _quadratic(1, p + 1, q),
          _quadratic(1, p, q + 1),
          _quadratic(1, p + 2, q - 2),
          _quadratic(1, p - 1, q - 1),
        ],
        explanation: '$function은 f($a)=$c이고 f′($a)=2×$a+$p=$m을 모두 만족한다.',
      );
    }
    return _mc(
      typeId: 'd01_const_cond',
      stem:
          'f(x)=x²+px+q가 f($a)=$c, f′($a)=$m을 만족한다. 다음 후보 중 두 조건을 모두 만족하는 (p,q)의 개수는?\n후보: ($p,$q), (${p + 1},$q), ($p,${q + 1}), (${p - 1},${q - 1}), (${p + 2},${q + 2})',
      options: const ['1개', '2개', '3개', '4개', '5개'],
      explanation:
          '미분계수 조건에서 p=$p가 유일하고, 함숫값 조건에서 q=$q가 유일하다. 따라서 두 조건을 모두 만족하는 후보는 1개이다.',
    );
  }

  static MathProblem _derivativeDefinition(Random random) {
    final mode = random.nextInt(4);
    final a = _nonZero(random, -4, 4);
    final b = -5 + random.nextInt(11);
    final c = -6 + random.nextInt(13);
    final x = _nonZero(random, -3, 3);
    final function = _quadratic(a, b, c);
    final derivative = _linear(2 * a, b);
    if (mode == 0) {
      return _mc(
        typeId: 'd02_def_function',
        stem: '모든 실수에서 정의된 f(x)=$function의 도함수로 옳은 것은?',
        options: [
          'f′(x)=$derivative',
          'f′(x)=${_linear(a, b)}',
          'f′(x)=${_linear(2 * a, b + 1)}',
          'f′(x)=$function',
          'f′(x)=${_fmt(c)}',
        ],
        explanation:
            '정의식에서 f(x+h)−f(x)를 h로 나눈 뒤 h→0으로 보내면 f′(x)=$derivative이다.',
      );
    }
    if (mode == 1) {
      final value = 2 * a * x + b;
      return _numberMc(
        typeId: 'd02_def_function',
        stem: '모든 실수에서 정의된 f(x)=$function의 도함수를 정의로 구할 때 f′(${_fmt(x)})의 값은?',
        correct: value,
        explanation:
            '정의로 얻은 도함수는 f′(x)=$derivative이므로 f′(${_fmt(x)})=${_fmt(value)}이다.',
      );
    }
    if (mode == 2) {
      return _mc(
        typeId: 'd02_def_function',
        stem: 'f(x)=$function의 도함수를 정의로 구하는 과정에 대한 올바른 교정을 고르시오.',
        options: [
          'x는 고정하고 h만 0으로 보내야 한다.',
          'x와 h를 동시에 0으로 보내야 한다.',
          'f(x+h)와 f(x)를 더한 뒤 h로 나누어야 한다.',
          'h=0을 먼저 대입한 뒤 분모를 약분해야 한다.',
          '도함수는 한 점의 함숫값이므로 x를 남기면 안 된다.',
        ],
        explanation: '도함수의 정의에서는 입력 x를 임의로 고정하고 h≠0에서 식을 정리한 뒤 h만 0으로 보낸다.',
      );
    }
    final slope = _nonZero(random, -6, 6);
    final intercept = -8 + random.nextInt(17);
    final wrongConstant = intercept == slope ? intercept + 1 : intercept;
    return _mc(
      typeId: 'd02_def_function',
      stem:
          '모든 실수에서 정의된 일차함수 f(x)=${_linear(slope, intercept)}의 도함수에 대한 설명으로 옳은 것은?',
      options: [
        '모든 실수 x에서 f′(x)=${_fmt(slope)}이다.',
        '모든 실수 x에서 f′(x)=${_fmt(wrongConstant)}이다.',
        '도함수에 x가 없으므로 도함수의 정의역은 비어 있다.',
        '함숫값이 변하므로 도함수도 x에 따라 변한다.',
        '도함수는 원래 함수와 같은 일차함수이다.',
      ],
      explanation:
          '일차함수의 평균변화율은 어느 점에서나 기울기 ${_fmt(slope)}이므로 도함수는 그 값을 출력하는 상수함수이다.',
    );
  }

  static MathProblem _valueSlopeDerivative(Random random) {
    final mode = random.nextInt(4);
    final a = _nonZero(random, -3, 3);
    final b = -5 + random.nextInt(11);
    final c = -6 + random.nextInt(13);
    final x = -3 + random.nextInt(7);
    final fx = a * x * x + b * x + c;
    final slope = 2 * a * x + b;
    final function = _quadratic(a, b, c);
    final derivative = _linear(2 * a, b);
    if (mode == 0) {
      return _mc(
        typeId: 'd02_value_slope',
        stem:
            'f(x)=$function에 대하여 f(${_fmt(x)}), f′(x), f′(${_fmt(x)})를 차례로 바르게 나열한 것은?',
        options: [
          'f(${_fmt(x)})=${_fmt(fx)}, f′(x)=$derivative, f′(${_fmt(x)})=${_fmt(slope)}',
          'f(${_fmt(x)})=${_fmt(fx + 1)}, f′(x)=$derivative, f′(${_fmt(x)})=${_fmt(slope)}',
          'f(${_fmt(x)})=${_fmt(fx)}, f′(x)=${_linear(2 * a, b + 1)}, f′(${_fmt(x)})=${_fmt(slope)}',
          'f(${_fmt(x)})=${_fmt(fx)}, f′(x)=$derivative, f′(${_fmt(x)})=${_fmt(slope + 1)}',
          'f(${_fmt(x)})=${_fmt(fx - 1)}, f′(x)=${_linear(2 * a, b - 1)}, f′(${_fmt(x)})=${_fmt(slope - 1)}',
        ],
        explanation:
            'f(${_fmt(x)})는 함숫값 ${_fmt(fx)}, f′(x)는 함수 $derivative, f′(${_fmt(x)})는 접선 기울기 ${_fmt(slope)}이다.',
      );
    }
    if (mode == 1) {
      final x1 = x - 2;
      final x2 = x + 1;
      final x3 = x + 3;
      final s1 = 2 * a * x1 + b;
      final s2 = 2 * a * x2 + b;
      final s3 = 2 * a * x3 + b;
      return _mc(
        typeId: 'd02_value_slope',
        stem:
            '함수 f의 미분계수가 x=${_fmt(x1)}, ${_fmt(x2)}, ${_fmt(x3)}에서 각각 ${_fmt(s1)}, ${_fmt(s2)}, ${_fmt(s3)}이다. 반드시 옳은 것은?',
        options: [
          'f′(${_fmt(x2)})=${_fmt(s2)}이다.',
          'f(${_fmt(x2)})=${_fmt(s2)}이다.',
          'f′(x)=$derivative가 모든 실수에서 성립한다.',
          'f(${_fmt(x1)})<f(${_fmt(x2)})<f(${_fmt(x3)})이다.',
          'f는 반드시 이차함수이다.',
        ],
        explanation:
            '표에서 직접 확인할 수 있는 것은 각 입력의 미분계수뿐이다. 유한한 몇 점의 값으로 도함수 전체나 원함숫값을 정할 수 없다.',
      );
    }
    if (mode == 2) {
      return _mc(
        typeId: 'd02_value_slope',
        stem:
            '함수 f가 x=${_fmt(x)}에서 미분가능하고 f′(${_fmt(x)})=${_fmt(slope)}일 때 반드시 옳은 설명은?',
        options: [
          'x=${_fmt(x)}에서 원함수의 접선 기울기는 ${_fmt(slope)}이다.',
          'f(${_fmt(x)})=${_fmt(slope)}이다.',
          '도함수의 모든 함숫값은 ${_fmt(slope)}이다.',
          '원함수는 x=${_fmt(x)}에서 x축과 만난다.',
          '원함수의 정의역은 x=${_fmt(x)} 하나뿐이다.',
        ],
        explanation:
            'f′(${_fmt(x)})는 그 입력에서의 미분계수이며 원함수 그래프의 접선 기울기이다. 원함숫값과는 다른 정보이다.',
      );
    }
    final shift = _nonZero(random, -7, 7);
    return _mc(
      typeId: 'd02_value_slope',
      stem: '열린구간 I에서 g(x)=f(x)${_signed(shift)}이고 f가 I에서 미분가능하다. 반드시 옳은 것은?',
      options: [
        'I의 모든 x에서 g′(x)=f′(x)이다.',
        'I의 모든 x에서 g′(x)=f′(x)${_signed(shift)}이다.',
        'I의 모든 x에서 g′(x)=${_fmt(shift)}이다.',
        'g의 y값은 f의 y값과 항상 같다.',
        '상수를 더하면 g는 I에서 미분가능하지 않다.',
      ],
      explanation: '같은 상수를 두 함수값에 더하면 변화량에서 서로 소거되므로 각 입력의 평균변화율과 미분계수가 그대로이다.',
    );
  }

  static MathProblem _derivativeGraph(Random random) {
    final mode = random.nextInt(4);
    final m = _nonZero(random, -3, 3);
    final b = -4 + random.nextInt(9);
    final x = -3 + random.nextInt(7);
    final value = m * x + b;
    final extras = FunctionProblemExtras(
      kind: FunctionQuizKind.slopeFromGraph,
      slopeNumerator: m,
      slopeDenominator: 1,
      yIntercept: b,
      showGraph: true,
      showPointCoordinates: true,
    );
    if (mode == 0) {
      return _numberMc(
        typeId: 'd02_derivative_graph',
        stem: '도함수의 그래프가 y=f′(x)=${_linear(m, b)}일 때 f′(${_fmt(x)})의 값은?',
        correct: value,
        explanation:
            '도함수 그래프에서 x=${_fmt(x)}일 때의 y값이 f′(${_fmt(x)})이므로 ${_fmt(value)}이다.',
        functionExtras: extras,
      );
    }
    if (mode == 1) {
      final sign = value > 0
          ? '양수'
          : value < 0
          ? '음수'
          : '0';
      return _mc(
        typeId: 'd02_derivative_graph',
        stem:
            '도함수의 그래프가 y=f′(x)=${_linear(m, b)}일 때 x=${_fmt(x)}에서 원함수 f의 접선 기울기에 대한 설명으로 옳은 것은?',
        options: [
          '접선 기울기는 $sign이다.',
          '원함수의 y값이 ${_fmt(value)}이다.',
          '도함수 그래프의 y값은 원함수의 y값을 뜻한다.',
          '도함수 그래프의 기울기 ${_fmt(m)}와 반드시 같다.',
          '도함수 그래프만으로는 접선 기울기의 부호도 알 수 없다.',
        ],
        explanation:
            '도함수 그래프의 x=${_fmt(x)}에서 y값은 ${_fmt(value)}이므로 원함수의 접선 기울기는 $sign이다.',
        functionExtras: extras,
      );
    }
    if (mode == 2) {
      final x2 = x + 1 + random.nextInt(3);
      final relation = m > 0
          ? 'f′(${_fmt(x)})<f′(${_fmt(x2)})'
          : 'f′(${_fmt(x)})>f′(${_fmt(x2)})';
      return _mc(
        typeId: 'd02_derivative_graph',
        stem:
            '도함수의 그래프가 y=f′(x)=${_linear(m, b)}일 때 두 점에서의 접선 기울기를 비교한 것으로 옳은 것은?',
        options: [
          relation,
          'f′(${_fmt(x)})=f′(${_fmt(x2)})',
          m > 0
              ? 'f′(${_fmt(x)})>f′(${_fmt(x2)})'
              : 'f′(${_fmt(x)})<f′(${_fmt(x2)})',
          '두 점의 원함숫값을 모르므로 비교할 수 없다.',
          '두 점의 x값 절댓값만 비교해야 한다.',
        ],
        explanation:
            '도함수 그래프의 두 y값을 비교하면 $relation이다. 이는 원함수의 두 접선 기울기를 비교한 결과이다.',
        functionExtras: extras,
      );
    }
    final shift = _nonZero(random, -6, 6);
    return _mc(
      typeId: 'd02_derivative_graph',
      stem:
          '열린구간 I에서 g(x)=f(x)${_signed(shift)}이다. f와 g의 도함수 그래프에 대한 설명으로 옳은 것은?',
      options: [
        'I에서 두 도함수 그래프는 일치한다.',
        'g의 도함수 그래프는 f의 도함수 그래프를 위로 ${shift.abs()}만큼 옮긴 것이다.',
        'g의 도함수 그래프는 f의 도함수 그래프를 아래로 ${shift.abs()}만큼 옮긴 것이다.',
        '두 원함수의 y값이 다르므로 도함수 그래프도 반드시 다르다.',
        '상수만큼 평행이동하면 g의 도함수는 정의되지 않는다.',
      ],
      explanation: '상수는 변화량에서 소거되므로 I의 모든 x에서 g′(x)=f′(x)이다.',
    );
  }

  static MathProblem _derivativeDomain(Random random) {
    final mode = random.nextInt(4);
    final a = -4 + random.nextInt(9);
    if (mode == 0) {
      return _mc(
        typeId: 'd02_domain_points',
        stem:
            '모든 실수에서 정의된 f(x)=|x−(${_fmt(a)})|은 x=${_fmt(a)}에서만 미분가능하지 않다. 도함수 f′의 정의역은?',
        options: [
          'x=${_fmt(a)}인 점을 제외한 모든 실수',
          '모든 실수',
          '${_fmt(a)}만으로 이루어진 집합',
          '${_fmt(a)}보다 큰 실수',
          'x=${_fmt(a + 1)}인 점을 제외한 모든 실수',
        ],
        explanation:
            '도함수는 미분계수가 존재하는 입력에서 정의된다. 주어진 조건에 따라 x=${_fmt(a)}만 제외한다.',
      );
    }
    if (mode == 1) {
      final b = a + 1 + random.nextInt(4);
      return _mc(
        typeId: 'd02_domain_points',
        stem:
            '함수 f는 모든 실수에서 정의되고 x=${_fmt(a)}, ${_fmt(b)}에서만 미분가능하지 않다. 도함수 f′가 정의되지 않는 점의 개수는?',
        options: const ['2개', '0개', '1개', '3개', '무한히 많다'],
        explanation: '도함숫값은 미분계수가 있는 점에서만 정할 수 있으므로 주어진 두 점에서 정의되지 않는다.',
      );
    }
    if (mode == 2) {
      return _mc(
        typeId: 'd02_domain_points',
        stem: '함수 f가 x=${_fmt(a)}에서 정의되어 있지만 미분계수는 존재하지 않는다. 반드시 옳은 것은?',
        options: [
          'f′(${_fmt(a)})는 정의되지 않는다.',
          'f(${_fmt(a)})도 정의되지 않는다.',
          'f′(${_fmt(a)})=0이다.',
          'f′(${_fmt(a)})=f(${_fmt(a)})이다.',
          '도함수의 정의역은 원함수의 정의역과 항상 같다.',
        ],
        explanation:
            '원함숫값의 존재와 미분계수의 존재는 다른 조건이다. 미분계수가 없으면 그 입력의 도함숫값은 정할 수 없다.',
      );
    }
    return _mc(
      typeId: 'd02_domain_points',
      stem: '학생이 “원함수가 x=${_fmt(a)}에서 정의되므로 도함수도 그 점에서 정의된다.”라고 말했다. 올바른 교정은?',
      options: [
        '원함수가 정의되어도 그 점의 미분계수가 존재해야 도함숫값을 정할 수 있다.',
        '원함수가 정의되면 도함숫값은 항상 원함숫값과 같다.',
        '도함수는 원함수보다 언제나 정의역이 넓다.',
        '원함수의 함숫값이 0일 때만 도함수가 정의된다.',
        '도함수의 정의역은 언제나 공집합이다.',
      ],
      explanation: '도함수의 정의역은 원함수의 정의역 중에서 미분계수가 존재하는 입력들의 집합이다.',
    );
  }

  static MathProblem _continuityJudge(Random random) {
    final mode = random.nextInt(4);
    final c = -3 + random.nextInt(7);
    final limit = -5 + random.nextInt(11);
    final actual = limit + _nonZero(random, -4, 4);
    if (mode == 0) {
      return _mc(
        typeId: 'd03_judge',
        stem:
            '모든 실수에서 정의된 함수 f가 x≠${_fmt(c)}에서 f(x)=(x−(${_fmt(c)}))²${_signed(limit)}이고 f(${_fmt(c)})=${_fmt(actual)}이다. x=${_fmt(c)}에서의 판정으로 옳은 것은?',
        options: [
          '불연속이고 미분가능하지 않다.',
          '연속이고 미분계수는 0이다.',
          '연속이지만 미분가능하지 않다.',
          '불연속이지만 주변 기울기가 0으로 가므로 미분가능하다.',
          '함숫값이 존재하므로 연속 여부를 더 확인할 필요가 없다.',
        ],
        explanation:
            '주변 함수값은 ${_fmt(limit)}로 가지만 실제 f(${_fmt(c)})=${_fmt(actual)}이므로 불연속이다. 미분가능하면 연속이어야 하므로 미분가능하지도 않다.',
      );
    }
    final leftSlope = _nonZero(random, -4, 4);
    final sameSlope = mode == 2;
    var rightSlope = sameSlope ? leftSlope : _nonZero(random, -4, 4);
    if (!sameSlope && rightSlope == leftSlope) {
      rightSlope += rightSlope == 4 ? -1 : 1;
    }
    final boundaryValue = -5 + random.nextInt(11);
    final leftIntercept = boundaryValue - leftSlope * c;
    final rightIntercept = boundaryValue - rightSlope * c;
    if (mode == 1) {
      return _mc(
        typeId: 'd03_judge',
        stem:
            '함수 f가 x<${_fmt(c)}에서 f(x)=${_linear(leftSlope, leftIntercept)}, x≥${_fmt(c)}에서 f(x)=${_linear(rightSlope, rightIntercept)}이다. x=${_fmt(c)}에서 옳은 판정은?',
        options: [
          '연속이지만 미분가능하지 않다.',
          '불연속이고 미분가능하지 않다.',
          '연속이고 미분계수는 ${_fmt(leftSlope)}이다.',
          '연속이고 미분계수는 ${_fmt(rightSlope)}이다.',
          '좌우 기울기의 평균이 미분계수이다.',
        ],
        explanation:
            '두 조각의 경계값은 모두 ${_fmt(boundaryValue)}여서 연속이다. 하지만 좌우 기울기는 ${_fmt(leftSlope)}, ${_fmt(rightSlope)}로 다르므로 미분가능하지 않다.',
      );
    }
    if (mode == 2) {
      return _mc(
        typeId: 'd03_judge',
        stem:
            '함수 f가 x<${_fmt(c)}에서 f(x)=${_linear(leftSlope, leftIntercept)}, x≥${_fmt(c)}에서 f(x)=${_linear(rightSlope, rightIntercept)}이다. x=${_fmt(c)}에서 반드시 옳은 것은?',
        options: [
          '연속이고 미분계수는 ${_fmt(leftSlope)}이다.',
          '연속이지만 미분가능하지 않다.',
          '불연속이지만 미분계수는 존재한다.',
          '함숫값은 ${_fmt(boundaryValue + 1)}이다.',
          '좌미분계수와 우미분계수의 부호가 다르다.',
        ],
        explanation:
            '경계의 실제값과 좌우 극한은 모두 ${_fmt(boundaryValue)}이고 좌우 기울기도 ${_fmt(leftSlope)}로 같다. 따라서 연속이고 미분가능하다.',
      );
    }
    return _mc(
      typeId: 'd03_judge',
      stem:
          '함수 f가 x=${_fmt(c)}에서 정의되어 있고 좌극한과 우극한은 같은 유한한 값이지만 그 값이 f(${_fmt(c)})와 다르다. 다음 중 옳은 것만을 고른 것은?\nㄱ. 함수의 극한은 존재한다.  ㄴ. x=${_fmt(c)}에서 연속이다.  ㄷ. x=${_fmt(c)}에서 미분가능하다.',
      options: const ['ㄱ', 'ㄴ', 'ㄷ', 'ㄱ, ㄴ', 'ㄱ, ㄴ, ㄷ'],
      explanation:
          '좌우 극한이 같으므로 함수의 극한은 존재한다. 그러나 그 값이 실제 함수값과 달라 불연속이고, 따라서 미분가능하지 않다.',
    );
  }

  static MathProblem _piecewiseConstants(Random random) {
    final mode = random.nextInt(4);
    final c = -2 + random.nextInt(5);
    final lead = _nonZero(random, -3, 3);
    final linear = -4 + random.nextInt(9);
    final constant = -5 + random.nextInt(11);
    final a = 2 * lead * c + linear;
    final value = lead * c * c + linear * c + constant;
    final b = value - a * c;
    final left = _quadratic(lead, linear, constant);
    if (mode == 0) {
      return _numberMc(
        typeId: 'd03_piece_const',
        stem:
            '함수 f가 x<${_fmt(c)}에서 f(x)=$left, x≥${_fmt(c)}에서 f(x)=ax+b이다. x=${_fmt(c)}에서 미분가능할 때 a+b의 값은?',
        correct: a + b,
        explanation:
            '좌우 기울기가 같아야 하므로 a=${_fmt(a)}이다. 연속 조건 ${_fmt(a * c)}+b=${_fmt(value)}에서 b=${_fmt(b)}이므로 a+b=${_fmt(a + b)}이다.',
      );
    }
    if (mode == 1) {
      return _mc(
        typeId: 'd03_piece_const',
        stem:
            '함수 f가 x<${_fmt(c)}에서 f(x)=$left, x≥${_fmt(c)}에서 f(x)=ax+b이다. x=${_fmt(c)}에서 미분가능하게 하는 (a,b)는?',
        options: [
          '(${_fmt(a)}, ${_fmt(b)})',
          '(${_fmt(a + 1)}, ${_fmt(b)})',
          '(${_fmt(a)}, ${_fmt(b + 1)})',
          '(${_fmt(a - 1)}, ${_fmt(b + c)})',
          '(${_fmt(a + 2)}, ${_fmt(b - 2)})',
        ],
        explanation:
            '미분가능 조건에서 오른쪽 기울기 a는 왼쪽 경계 기울기 ${_fmt(a)}와 같아야 한다. 이어서 함수값 일치 조건으로 b=${_fmt(b)}를 얻는다.',
      );
    }
    if (mode == 2) {
      final k = c + 1 + random.nextInt(4);
      final fk = a * k + b;
      return _numberMc(
        typeId: 'd03_piece_const',
        stem:
            '함수 f가 x<${_fmt(c)}에서 f(x)=$left, x≥${_fmt(c)}에서 f(x)=ax+b이고 x=${_fmt(c)}에서 미분가능하다. f(${_fmt(k)})의 값은?',
        correct: fk,
        explanation:
            '미분가능 조건으로 a=${_fmt(a)}, b=${_fmt(b)}를 얻는다. ${_fmt(k)}≥${_fmt(c)}이므로 오른쪽 식에 대입하여 f(${_fmt(k)})=${_fmt(fk)}이다.',
      );
    }
    return _numberMc(
      typeId: 'd03_piece_const',
      stem:
          '함수 f가 x<${_fmt(c)}에서 f(x)=$left, x≥${_fmt(c)}에서 f(x)=ax+b이고 x=${_fmt(c)}에서 미분가능하다. ab의 값은?',
      correct: a * b,
      explanation:
          '연속 조건과 좌우 기울기 일치 조건을 함께 풀면 a=${_fmt(a)}, b=${_fmt(b)}이다. 따라서 ab=${_fmt(a * b)}이다.',
    );
  }

  static MathProblem _absoluteDifferentiability(Random random) {
    final mode = random.nextInt(4);
    final c = -3 + random.nextInt(7);
    final u = 'x−(${_fmt(c)})';
    if (mode == 0) {
      return _mc(
        typeId: 'd03_abs_point',
        stem: '모든 실수에서 정의된 f(x)=($u)|$u|에 대하여 x=${_fmt(c)}에서의 판정으로 옳은 것은?',
        options: const [
          '미분가능하고 미분계수는 0이다.',
          '연속이지만 미분가능하지 않다.',
          '불연속이고 미분가능하지 않다.',
          '미분가능하고 미분계수는 1이다.',
          '미분가능하고 미분계수는 −1이다.',
        ],
        explanation:
            'h를 사용한 실제 평균변화율은 h|h|/h=|h|이고 양쪽에서 0으로 간다. 따라서 미분가능하고 미분계수는 0이다.',
      );
    }
    if (mode == 1) {
      return _mc(
        typeId: 'd03_abs_point',
        stem: '모든 실수에서 정의된 f(x)=|$u|에 대하여 x=${_fmt(c)}에서 옳은 설명은?',
        options: const [
          '연속이지만 좌우 미분계수가 −1과 1로 달라 미분가능하지 않다.',
          '연속이고 미분계수는 0이다.',
          '불연속이므로 미분가능하지 않다.',
          '오른쪽 미분계수만 존재하면 미분가능하다.',
          '좌우 미분계수의 평균 0을 미분계수로 정한다.',
        ],
        explanation: '함숫값은 이어지지만 |h|/h의 좌극한은 −1, 우극한은 1이다. 두 값이 달라 미분가능하지 않다.',
      );
    }
    if (mode == 2) {
      final d = c + 1 + random.nextInt(3);
      return _mc(
        typeId: 'd03_abs_point',
        stem:
            '다음 함수 중 x=${_fmt(c)}에서 미분가능한 함수만을 있는 대로 고른 것은?\nㄱ. |$u|  ㄴ. ($u)|$u|  ㄷ. ($u)²|$u|',
        options: const ['ㄴ, ㄷ', 'ㄱ', 'ㄴ', 'ㄱ, ㄷ', 'ㄱ, ㄴ, ㄷ'],
        explanation:
            'ㄱ은 좌우 기울기가 −1과 1로 다르다. ㄴ의 비는 |h|, ㄷ의 비는 h|h|이므로 두 함수는 미분계수 0을 갖는다. 따라서 ㄴ, ㄷ이다. 기준을 확인하기 위한 보조점 ${_fmt(d)}는 판정에 영향을 주지 않는다.',
      );
    }
    final offset = _nonZero(random, -4, 4);
    return _mc(
      typeId: 'd03_abs_point',
      stem:
          '함수 f(x)=(${_difference('x', c - offset)})|$u|가 x=${_fmt(c)}에서 미분가능한지 판단한 설명으로 옳은 것은?',
      options: [
        '연속이지만 좌우 미분계수가 ${_fmt(-offset)}, ${_fmt(offset)}으로 달라 미분가능하지 않다.',
        '절댓값이 있으므로 함수는 x=${_fmt(c)}에서 불연속이다.',
        '앞의 인수가 0이 아니어도 미분계수는 항상 0이다.',
        '좌우 미분계수의 평균을 미분계수로 정하므로 미분가능하다.',
        '함숫값이 0이므로 반드시 미분가능하다.',
      ],
      explanation:
          '경계에서 함수값은 0으로 이어지지만 평균변화율의 주된 항은 ${_fmt(offset)}|h|/h이다. 좌우 값이 ${_fmt(-offset)}, ${_fmt(offset)}으로 달라 미분가능하지 않다.',
    );
  }

  static MathProblem _combinationDifferentiability(Random random) {
    final mode = random.nextInt(4);
    final c = -5 + random.nextInt(11);
    final u = 'x−(${_fmt(c)})';
    if (mode == 0) {
      return _mc(
        typeId: 'd03_combo_view',
        stem:
            'f(x)=$u, g(x)=|$u|일 때 x=${_fmt(c)}에서 미분가능한 것만을 있는 대로 고른 것은?\nㄱ. f+g  ㄴ. fg  ㄷ. |f|',
        options: const ['ㄴ', 'ㄱ', 'ㄷ', 'ㄱ, ㄴ', 'ㄴ, ㄷ'],
        explanation:
            'f+g와 |f|는 좌우 기울기가 다르다. fg=($u)|$u|의 평균변화율은 |h|로 0에 가까워지므로 ㄴ만 미분가능하다.',
      );
    }
    if (mode == 1) {
      return _mc(
        typeId: 'd03_combo_view',
        stem: '함수 f는 x=${_fmt(c)}에서 미분가능하고 g는 같은 점에서 미분가능하지 않다. 반드시 옳은 것은?',
        options: [
          'f+g는 x=${_fmt(c)}에서 미분가능하지 않다.',
          'fg는 x=${_fmt(c)}에서 반드시 미분가능하지 않다.',
          '|f|는 x=${_fmt(c)}에서 반드시 미분가능하다.',
          'f−g는 x=${_fmt(c)}에서 반드시 미분가능하다.',
          'g²은 x=${_fmt(c)}에서 반드시 미분가능하지 않다.',
        ],
        explanation:
            'f+g가 미분가능하다고 가정하면 g=(f+g)−f도 미분가능해야 하므로 모순이다. 곱과 절댓값은 구체적인 함수에 따라 달라진다.',
      );
    }
    if (mode == 2) {
      return _mc(
        typeId: 'd03_combo_view',
        stem:
            'f(x)=$u, g(x)=|$u|일 때 x=${_fmt(c)}에서 미분가능한 함수의 개수는?\nf+g, fg, |f|, f−g',
        options: const ['1개', '0개', '2개', '3개', '4개'],
        explanation:
            'fg=($u)|$u|만 미분가능하다. f+g, |f|, f−g는 좌우 기울기가 달라 미분가능하지 않으므로 1개이다.',
      );
    }
    return _mc(
      typeId: 'd03_combo_view',
      stem:
          '학생이 “미분가능하지 않은 함수 g가 곱에 포함되면 fg도 항상 미분가능하지 않다.”라고 말했다. x=${_fmt(c)}에서 이 주장을 반박하는 예로 옳은 것은?',
      options: [
        'f(x)=$u, g(x)=|$u|',
        'f(x)=1, g(x)=|$u|',
        'f(x)=2, g(x)=|$u|',
        'f(x)=−1, g(x)=|$u|',
        'f(x)=3, g(x)=|$u|',
      ],
      explanation:
          'f(x)=$u는 미분가능하고 g(x)=|$u|는 미분가능하지 않지만, 곱 ($u)|$u|는 미분계수 0을 가져 미분가능하다.',
    );
  }

  static MathProblem _differentiabilityError(Random random) {
    final mode = random.nextInt(4);
    final c = -3 + random.nextInt(7);
    final slope = _nonZero(random, -5, 5);
    if (mode == 0) {
      return _mc(
        typeId: 'd03_fix_error',
        stem: '학생이 “함수가 x=${_fmt(c)}에서 연속이므로 그 점에서 미분가능하다.”라고 말했다. 올바른 교정은?',
        options: [
          '연속이어도 좌우 기울기가 다를 수 있으므로 실제 평균변화율의 좌우 극한을 확인해야 한다.',
          '연속이면 미분계수는 항상 0이다.',
          '연속이면 좌미분계수만 확인하면 된다.',
          '함숫값이 존재하면 연속 여부와 관계없이 미분가능하다.',
          '접선의 기울기는 좌우 기울기의 평균으로 정한다.',
        ],
        explanation:
            '미분가능이면 연속이지만 그 역은 성립하지 않는다. |x−(${_fmt(c)})|은 연속이지만 경계의 좌우 기울기가 달라 반례가 된다.',
      );
    }
    if (mode == 1) {
      return _mc(
        typeId: 'd03_fix_error',
        stem:
            'x=${_fmt(c)}의 왼쪽에서 f(${_fmt(c)}+h)−f(${_fmt(c)})=${_fmt(slope)}h이다. 학생이 거리는 양수라며 분모 h를 −h로 바꿨다. 올바른 설명은?',
        options: [
          'h는 부호를 가진 x값 변화량이므로 그대로 사용하며 좌미분계수는 ${_fmt(slope)}이다.',
          '왼쪽에서는 언제나 분모를 −h로 바꾸며 좌미분계수는 ${_fmt(-slope)}이다.',
          '분모를 |h|로 바꾸어야 좌미분계수가 존재한다.',
          'h<0이면 변화량의 비는 정의되지 않는다.',
          '왼쪽 기울기는 거리만으로 계산하므로 항상 양수이다.',
        ],
        explanation:
            '분모는 양수인 거리가 아니라 실제 x값 변화량 h이다. h<0이어도 ${_fmt(slope)}h/h=${_fmt(slope)}이다.',
      );
    }
    if (mode == 2) {
      final actual = _nonZero(random, -5, 5);
      return _mc(
        typeId: 'd03_fix_error',
        stem:
            'x≠${_fmt(c)}에서 f(x)=(x−(${_fmt(c)}))²이고 f(${_fmt(c)})=${_fmt(actual)}이다. 학생이 주변 도함수가 0으로 가까워지므로 x=${_fmt(c)}에서 미분가능하다고 했다. 올바른 교정은?',
        options: [
          '실제 함수값이 주변 극한 0과 달라 불연속이므로 미분가능하지 않다.',
          '주변 도함수의 극한만 존재하면 실제 함수값과 관계없이 미분가능하다.',
          '함숫값이 존재하므로 미분계수는 ${_fmt(actual)}이다.',
          '주변 도함수가 0이면 함수도 모든 점에서 0이다.',
          '불연속이어도 미분계수는 좌우 기울기의 평균으로 정한다.',
        ],
        explanation:
            '미분가능성을 판단할 때는 실제 f(${_fmt(c)})를 뺀 변화량의 비를 사용한다. 이 함수는 먼저 불연속이므로 미분가능하지 않다.',
      );
    }
    return _mc(
      typeId: 'd03_fix_error',
      stem:
          '함수식에 |x−(${_fmt(c)})|가 보이므로 무조건 x=${_fmt(c)}에서 미분가능하지 않다고 판정한 풀이를 바르게 고친 것은?',
      options: [
        '절댓값 기호만으로 단정하지 말고 실제 평균변화율의 좌우 극한을 계산해야 한다.',
        '절댓값이 있으면 항상 불연속이다.',
        '절댓값 안이 0이 되는 점에서는 항상 미분계수가 0이다.',
        '절댓값 함수는 오른쪽 미분계수만 사용한다.',
        '함숫값이 0이면 좌우 기울기를 확인할 필요가 없다.',
      ],
      explanation:
          '(x−(${_fmt(c)}))|x−(${_fmt(c)})|처럼 앞의 인수가 경계에서 0이면 꺾임이 사라질 수 있다. 실제 정의로 확인해야 한다.',
    );
  }

  static const _localShapes = <String>[
    'hole_point',
    'jump',
    'abs_corner',
    'quadratic_smooth',
    'linear_corner',
    'isolated',
    'touch',
    'flat_inflection',
  ];

  static const _localShapeNames = <String, String>{
    'hole_point': '구멍과 다른 채운 점',
    'jump': '점프',
    'abs_corner': '절댓값 꺾임',
    'quadratic_smooth': '이차곡선의 매끄러운 이음',
    'linear_corner': '두 직선의 꺾임',
    'isolated': '고립된 함수값',
    'touch': 'x축에 닿는 곡선',
    'flat_inflection': '기울기 0인 변곡점',
  };

  static GeometryDiagramExtras _localShapeGraph(String shape, int c) =>
      GeometryDiagramExtras(
        kind: GeometryDiagramKind.rationalLimitGraph,
        labels: ['derivativeShape', _localShapeNames[shape] ?? shape],
        markedSides: ['derivativeShape', shape, '$c'],
      );

  static List<String> _uniqueOptions(
    String correct,
    Iterable<String> distractors,
  ) {
    final out = <String>[correct];
    for (final option in distractors) {
      if (out.length == 5) break;
      if (!out.contains(option)) out.add(option);
    }
    if (out.length != 5) {
      throw StateError('5개의 서로 다른 보기를 만들지 못했습니다: $correct');
    }
    return out;
  }

  static MathProblem _markAndApproach(Random random) {
    final mode = random.nextInt(4);
    final c = -2 + random.nextInt(5);
    final shape = _localShapes[random.nextInt(_localShapes.length)];
    final extras = _localShapeGraph(shape, c);
    final smooth =
        shape == 'quadratic_smooth' ||
        shape == 'touch' ||
        shape == 'flat_inflection';
    final limitExists = shape != 'jump';
    final continuous =
        smooth || shape == 'abs_corner' || shape == 'linear_corner';
    final differentiable = smooth;
    final name = _localShapeNames[shape]!;
    if (mode == 0) {
      return _mc(
        typeId: 'd04_mark_approach',
        stem: '오른쪽은 x=${_fmt(c)} 근처의 $name 그래프이다. 표시점과 접근 경로를 구별하여 옳게 판정한 것은?',
        options: _uniqueOptions(
          '극한 ${limitExists ? '존재' : '없음'}, ${continuous ? '연속' : '불연속'}, ${differentiable ? '미분가능' : '미분가능하지 않음'}',
          const [
            '극한 없음, 연속, 미분가능',
            '극한 존재, 불연속, 미분가능',
            '극한 없음, 불연속, 미분가능',
            '극한 존재, 연속, 미분가능',
            '극한 존재, 연속, 미분가능하지 않음',
            '극한 존재, 불연속, 미분가능하지 않음',
            '극한 없음, 불연속, 미분가능하지 않음',
          ],
        ),
        explanation:
            '빈점·채운점과 좌우 곡선을 따로 읽는다. 이 그래프에서는 극한이 ${limitExists ? '존재하고' : '존재하지 않고'}, ${continuous ? '실제값과 접근값이 일치한다' : '연속 조건을 만족하지 않는다'}. ${differentiable ? '좌우 기울기도 같아 미분가능하다.' : (continuous ? '좌우 기울기가 달라 미분가능하지 않다.' : '불연속이므로 미분가능하지 않다.')}',
        geometryExtras: extras,
      );
    }
    if (mode == 1) {
      return _mc(
        typeId: 'd04_mark_approach',
        stem:
            'x=${_fmt(c)} 근처의 $name 그래프를 보고 한 학생이 “빈점이나 꺾임이 보이면 함수가 아니다.”라고 말했다. 올바른 교정은?',
        options: const [
          '함수 여부는 각 입력에 실제값이 하나씩 대응하는지로 판단하고, 연속·미분가능 여부는 따로 판정한다.',
          '빈점이 하나라도 있으면 정의역 전체에서 함수가 아니다.',
          '연속인 함수만 함수라고 부른다.',
          '채운점보다 빈점을 실제 함수값으로 읽는다.',
          '수직 안내선 위의 모든 점도 함수값에 포함한다.',
        ],
        explanation:
            '함수인지, 연속인지, 미분가능한지는 서로 다른 질문이다. 실제 함수값은 채운점으로 읽고 접근값은 좌우 곡선으로 확인한다.',
        geometryExtras: extras,
      );
    }
    if (mode == 2) {
      final approach = -2 + random.nextInt(5);
      final actual = approach + 1 + random.nextInt(3);
      return _numberMc(
        typeId: 'd04_mark_approach',
        stem:
            'x=${_fmt(c)}에서 좌우 접근값은 모두 ${_fmt(approach)}이고 실제 f(${_fmt(c)})=${_fmt(actual)}이다. 다른 점은 그대로 두고 f(${_fmt(c)})만 k로 바꾸어 연속이 되게 할 때 k는?',
        correct: approach,
        explanation:
            '한 점의 실제값을 바꾸어도 주변 접근값은 바뀌지 않는다. 공통 접근값 ${_fmt(approach)}와 같게 두어야 하므로 k=${_fmt(approach)}이다.',
        geometryExtras: _localShapeGraph('hole_point', c),
      );
    }
    return _mc(
      typeId: 'd04_mark_approach',
      stem: '오른쪽 $name 그래프에서 x=${_fmt(c)}의 함수값·극한·미분가능성을 읽는 순서로 옳은 것은?',
      options: const [
        '채운점으로 실제값 확인 → 좌우 곡선으로 극한 확인 → 연속이면 좌우 기울기 비교',
        '빈점 확인 → 곧바로 미분가능 판정 → 함수값 확인',
        '수직 안내선 확인 → 안내선 위 모든 y값을 함수값으로 사용',
        '오른쪽 기울기만 확인 → 연속 여부 생략',
        '그래프의 굽기만 눈대중으로 보고 실제 표시점은 무시',
      ],
      explanation:
          '실제값과 접근값을 구분해 연속을 먼저 판정한 뒤, 실제 함수값을 기준으로 좌우 변화량의 비가 같은지 확인한다.',
      geometryExtras: extras,
    );
  }

  static GeometryDiagramExtras _piece2Graph({
    required int leftSlope,
    required int leftIntercept,
    required int rightSlope,
    required int rightIntercept,
    required int c,
    required int? actual,
  }) => GeometryDiagramExtras(
    kind: GeometryDiagramKind.rationalLimitGraph,
    labels: const ['piece2', '구간별 함수'],
    markedSides: [
      'piece2',
      '$leftSlope',
      '$leftIntercept',
      '$rightSlope',
      '$rightIntercept',
      '$c',
      actual == null ? 'none' : '$actual',
    ],
  );

  static MathProblem _piecewiseJudgment(Random random) {
    final mode = random.nextInt(4);
    final c = -2 + random.nextInt(5);
    final value = -3 + random.nextInt(7);
    final leftSlope = _nonZero(random, -3, 3);
    var rightSlope = _nonZero(random, -3, 3);
    if (mode.isOdd && rightSlope == leftSlope) {
      rightSlope += rightSlope > 0 ? 1 : -1;
    }
    if (mode == 0 || mode == 2) rightSlope = leftSlope;
    final leftIntercept = value - leftSlope * c;
    final rightIntercept = value - rightSlope * c;
    final extras = _piece2Graph(
      leftSlope: leftSlope,
      leftIntercept: leftIntercept,
      rightSlope: rightSlope,
      rightIntercept: rightIntercept,
      c: c,
      actual: value,
    );
    if (mode == 0) {
      // 오른쪽 식은 경계점 기준 꼴로 적어 같은 직선인지 직접 확인하게 한다.
      final slopeText = rightSlope == 1
          ? ''
          : rightSlope == -1
          ? '−'
          : _fmt(rightSlope);
      final rightForm =
          '$slopeText(${_difference('x', c)})${value == 0 ? '' : value > 0 ? '+$value' : '−${-value}'}';
      return _mc(
        typeId: 'd04_piece_flag',
        stem:
            '함수 f가 x<${_fmt(c)}에서 ${_linear(leftSlope, leftIntercept)}, x≥${_fmt(c)}에서 $rightForm이다. 구간을 나누어 정의했으므로 x=${_fmt(c)}에서 미분가능하지 않다는 설명을 바르게 고친 것은?',
        options: [
          '실제값과 좌우 극한이 ${_fmt(value)}로 같고 좌우 기울기도 ${_fmt(leftSlope)}로 같아 미분가능하다.',
          '서로 다른 식이면 연속일 수 없다.',
          '함수값 ${_fmt(value)}가 곧 미분계수이다.',
          '빈점이 없으므로 계산 없이 미분가능하다.',
          '연속이지만 좌우 기울기는 확인할 필요가 없다.',
        ],
        explanation:
            '구간을 나누어 정의했다는 사실만으로 결론을 내리지 않는다. 경계값과 좌우 접근값, 좌우 기울기를 계산하면 모두 일치한다.',
        geometryExtras: extras,
      );
    }
    if (mode == 1) {
      return _mc(
        typeId: 'd04_piece_flag',
        stem:
            'x=${_fmt(c)}에서 두 일차식의 함수값은 ${_fmt(value)}로 이어지지만 왼쪽 기울기는 ${_fmt(leftSlope)}, 오른쪽 기울기는 ${_fmt(rightSlope)}이다. 옳은 판정은?',
        options: const [
          '연속이지만 미분가능하지 않다.',
          '불연속이고 미분가능하지 않다.',
          '연속이고 미분계수는 함수값이다.',
          '좌우 기울기의 평균을 미분계수로 정한다.',
          '오른쪽 기울기만 미분계수로 사용한다.',
        ],
        explanation: '좌우 함수값은 같아 연속이지만 좌우 기울기가 다르므로 하나의 미분계수가 존재하지 않는다.',
        geometryExtras: extras,
      );
    }
    if (mode == 2) {
      final knownRight = rightSlope * c;
      return _numberMc(
        typeId: 'd04_piece_flag',
        stem:
            '함수 f가 x<${_fmt(c)}에서 ${_linear(leftSlope, leftIntercept)}, x≥${_fmt(c)}에서 ${_integerPolynomial({1: rightSlope})}+k이다. x=${_fmt(c)}에서 연속이 되게 하는 k는?',
        correct: value - knownRight,
        explanation:
            '왼쪽 접근값 ${_fmt(value)}와 오른쪽 실제값 ${_fmt(knownRight)}+k가 같아야 하므로 k=${_fmt(value - knownRight)}이다.',
        geometryExtras: extras,
      );
    }
    return _mc(
      typeId: 'd04_piece_flag',
      stem:
          '구간별 함수가 x=${_fmt(c)}에서 연속이고 좌미분계수는 ${_fmt(leftSlope)}, 우미분계수는 ${_fmt(rightSlope)}이다. 반드시 옳은 것은?',
      options: const [
        '좌우 미분계수가 다르면 그 점에서 미분가능하지 않다.',
        '연속이면 좌우 미분계수는 자동으로 같다.',
        '함수값이 존재하면 미분계수도 존재한다.',
        '두 기울기의 평균이 미분계수이다.',
        '구간별 식은 항상 경계에서 불연속이다.',
      ],
      explanation: '연속은 필요조건일 뿐이다. 실제 좌우 변화량의 비가 같은 유한한 값으로 가야 미분가능하다.',
      geometryExtras: extras,
    );
  }

  static MathProblem _tableSufficiency(Random random) {
    final mode = random.nextInt(4);
    final start = -2 + random.nextInt(4);
    final base = -3 + random.nextInt(7);
    final slope = -2 + random.nextInt(5);
    final table =
        '입력 | 좌극한 | 우극한 | f(a) | 좌기울기 | 우기울기\n'
        '${_fmt(start)} | ${_fmt(base)} | ${_fmt(base)} | ${_fmt(base)} | ${_fmt(slope)} | ${_fmt(slope)}\n'
        '${_fmt(start + 1)} | ${_fmt(base + 1)} | ${_fmt(base + 1)} | ${_fmt(base + 2)} | 미제공 | 미제공\n'
        '${_fmt(start + 2)} | ${_fmt(base - 1)} | ${_fmt(base - 1)} | ${_fmt(base - 1)} | ${_fmt(slope)} | ${_fmt(slope + 1)}';
    if (mode == 0) {
      return _numberMc(
        typeId: 'd04_table_sufficiency',
        stem: '다음 표에서 연속인 입력의 개수는?\n$table',
        correct: 2,
        explanation:
            '첫째와 셋째 입력은 좌우 극한과 실제값이 같다. 둘째 입력은 실제값이 공통극한과 달라 불연속이므로 연속인 입력은 2개이다.',
      );
    }
    if (mode == 1) {
      return _mc(
        typeId: 'd04_table_sufficiency',
        stem: '다음 표의 둘째 입력에 대하여 자료만으로 확정할 수 있는 결론은?\n$table',
        options: const [
          '좌우 극한은 존재하지만 실제값과 달라 불연속이고 미분가능하지 않다.',
          '기울기가 미제공이므로 연속 여부도 알 수 없다.',
          '미제공 칸은 0으로 채우므로 미분가능하다.',
          '좌우 극한이 같으므로 실제값과 관계없이 연속이다.',
          '좌우 기울기의 평균을 미분계수로 정한다.',
        ],
        explanation:
            '연속 여부는 좌우 접근값과 실제값으로 판정할 수 있다. 이미 불연속이므로 미분가능하지 않으며, 미제공 기울기를 임의로 0으로 채우지 않는다.',
      );
    }
    if (mode == 2) {
      return _numberMc(
        typeId: 'd04_table_sufficiency',
        stem: '다음 표에서 연속인 입력의 개수와 미분가능한 입력의 개수를 더한 값은?\n$table',
        correct: 3,
        explanation:
            '연속인 입력은 첫째와 셋째로 2개이다. 미분가능한 입력은 좌우 기울기까지 같은 첫째 하나이므로 합은 3이다.',
      );
    }
    return _mc(
      typeId: 'd04_table_sufficiency',
      stem: '다음 표를 읽는 방법으로 옳은 것은?\n$table',
      options: const [
        '미분가능한 입력은 연속인 입력에도 포함되므로 단순한 개수의 합과 중복 없이 센 개수를 구별한다.',
        '미제공 칸은 모두 0으로 해석한다.',
        '함수값과 미분계수는 같은 수로 읽는다.',
        '좌극한만 실제값과 같으면 연속이다.',
        '연속이면 좌우 기울기 자료를 확인할 필요가 없다.',
      ],
      explanation:
          '각 성질의 개수 합에서는 같은 입력을 여러 항목에서 셀 수 있지만, 중복 없이 모으라는 지시에서는 한 번만 센다.',
    );
  }

  static String _factor(int root, int multiplicity) {
    final base = root == 0
        ? 'x'
        : root > 0
        ? '(x−$root)'
        : '(x+${root.abs()})';
    return switch (multiplicity) {
      1 => base,
      2 => '$base²',
      _ => '$base³',
    };
  }

  static String _rootList(List<int> roots) =>
      roots.isEmpty ? '없다' : (roots..sort()).map(_fmt).join(', ');

  static MathProblem _absolutePolynomialPoints(Random random) {
    final mode = random.nextInt(4);
    final candidates = [-3, -2, -1, 0, 1, 2, 3]..shuffle(random);
    final rootCount = 2 + random.nextInt(2);
    final roots = candidates.take(rootCount).toList()..sort();
    final patterns = rootCount == 2
        ? const <List<int>>[
            [1, 1],
            [1, 2],
            [3, 1],
            [2, 1],
          ]
        : const <List<int>>[
            [1, 2, 1],
            [1, 3, 2],
            [2, 1, 2],
            [3, 1, 1],
          ];
    final multiplicities = patterns[random.nextInt(patterns.length)];
    final expression = [
      for (var i = 0; i < roots.length; i++)
        _factor(roots[i], multiplicities[i]),
    ].join();
    final nondiff = <int>[
      for (var i = 0; i < roots.length; i++)
        if (multiplicities[i] == 1) roots[i],
    ];
    final correctList = _rootList([...nondiff]);
    if (mode == 0) {
      final allRoots = _rootList([...roots]);
      final first = _fmt(roots.first);
      final last = _fmt(roots.last);
      return _mc(
        typeId: 'd04_abs_poly_nd',
        stem: '함수 f(x)=|$expression|가 미분가능하지 않은 x의 값을 모두 고른 것은?',
        options: _uniqueOptions(correctList, [
          allRoots,
          first,
          last,
          '없다',
          '0',
          '${_fmt(roots.first)}, 0',
          '−3, 3',
          '모든 실수',
        ]),
        explanation:
            '절댓값 안의 다항식이 0인 점 중 단순근에서는 부호가 바뀌며 좌우 기울기가 달라진다. 중근과 삼중근에서는 이 함수가 미분가능할 수 있고, 여기서는 단순근 ${correctList == '없다' ? '없음' : correctList}만 해당한다.',
      );
    }
    if (mode == 1) {
      return _numberMc(
        typeId: 'd04_abs_poly_nd',
        stem: '함수 f(x)=|$expression|가 미분가능하지 않은 점의 개수는?',
        correct: nondiff.length,
        explanation:
            '단순근에서만 절댓값에 의한 꺾임이 남는다. 따라서 미분가능하지 않은 점은 $correctList이고 개수는 ${nondiff.length}이다.',
      );
    }
    if (mode == 2) {
      final index = multiplicities.indexWhere((m) => m > 1);
      final target = index >= 0 ? roots[index] : roots.first;
      final mult = index >= 0 ? multiplicities[index] : 1;
      return _mc(
        typeId: 'd04_abs_poly_nd',
        stem:
            '학생이 f(x)=|$expression|에서 절댓값 안이 0이 되는 x=${_fmt(target)}은 무조건 미분가능하지 않다고 말했다. 올바른 교정은?',
        options: [
          mult == 1
              ? 'x=${_fmt(target)}은 단순근이어서 부호가 바뀌므로 실제 좌우 기울기를 계산하면 미분가능하지 않다.'
              : '근의 중복도도 확인해야 한다. x=${_fmt(target)}은 ${mult == 2 ? '중근' : '삼중근'}이어서 이 절댓값 함수는 그 점에서 미분가능하다.',
          '절댓값이 있으면 모든 근에서 항상 미분계수는 0이다.',
          '절댓값 안이 0이면 함수는 불연속이다.',
          '근의 중복도와 관계없이 오른쪽 기울기만 사용한다.',
          '좌우 기울기의 평균을 미분계수로 정한다.',
        ],
        explanation:
            '절댓값 기호만 보지 말고 근의 중복도와 실제 좌우 변화량의 비를 확인한다. 단순근은 꺾이지만 중근과 삼중근은 이 문제의 함수에서 미분가능하다.',
      );
    }
    final sum = nondiff.fold<int>(0, (total, value) => total + value);
    return _numberMc(
      typeId: 'd04_abs_poly_nd',
      stem: '함수 f(x)=|$expression|가 미분가능하지 않은 모든 x의 합은?',
      correct: sum,
      explanation:
          '단순근만 골라 더하면 ${nondiff.map(_fmt).join(' + ')}=${_fmt(sum)}이다.',
    );
  }

  static ({List<int> yL, List<int> yR, List<int?> fc}) _pieceVariant(
    Random random,
  ) {
    final variants = <({List<int> yL, List<int> yR, List<int?> fc})>[
      (
        yL: [1, 1, 2, 0, 0, 1],
        yR: [1, 2, 3, 0, 1, 2],
        fc: [1, null, 2, 0, 0, 1, 2],
      ),
      (
        yL: [-1, 0, 0, 2, 1, 1],
        yR: [0, 0, 1, 1, 1, 0],
        fc: [-1, 0, 0, 1, 1, 1, 0],
      ),
      (
        yL: [0, 1, 1, -1, -1, 0],
        yR: [1, 2, 0, -1, 0, 1],
        fc: [0, 1, 2, null, -1, 0, 1],
      ),
      (
        yL: [2, 1, 0, 0, 1, 0],
        yR: [1, 0, 0, 1, 0, -1],
        fc: [2, 1, 0, 2, 1, 0, -1],
      ),
      (
        yL: [-2, -1, 0, 1, 0, 0],
        yR: [-1, 0, 1, 0, 0, 1],
        fc: [-2, -1, 0, 1, 0, null, 1],
      ),
      (
        yL: [0, 0, 1, 1, -1, -1],
        yR: [0, 1, 1, 2, -1, 0],
        fc: [0, 0, 1, 1, 2, -1, 0],
      ),
    ];
    final base = variants[random.nextInt(variants.length)];
    final shift = -1 + random.nextInt(3);
    return (
      yL: [for (final v in base.yL) v + shift],
      yR: [for (final v in base.yR) v + shift],
      fc: [for (final v in base.fc) v == null ? null : v + shift],
    );
  }

  static GeometryDiagramExtras _pieceGraph(
    ({List<int> yL, List<int> yR, List<int?> fc}) graph,
  ) => GeometryDiagramExtras(
    kind: GeometryDiagramKind.rationalLimitGraph,
    labels: const ['piece6', '미분가능성 판정'],
    markedSides: [
      'piece6',
      for (var i = 0; i < 6; i++) ...['${graph.yL[i]}', '${graph.yR[i]}'],
      for (final value in graph.fc) value == null ? 'none' : '$value',
    ],
  );

  static ({
    List<int> limit,
    List<int> continuous,
    List<int> differentiable,
    List<int> nondiff,
  })
  _pieceStatus(({List<int> yL, List<int> yR, List<int?> fc}) graph) {
    const xs = [-3, -2, -1, 0, 1, 2, 3];
    final limit = <int>[];
    final continuous = <int>[];
    final differentiable = <int>[];
    final nondiff = <int>[];
    for (var j = 1; j <= 5; j++) {
      final lim = graph.yR[j - 1] == graph.yL[j];
      final cont = lim && graph.fc[j] != null && graph.fc[j] == graph.yR[j - 1];
      final leftSlope = graph.yR[j - 1] - graph.yL[j - 1];
      final rightSlope = graph.yR[j] - graph.yL[j];
      final diff = cont && leftSlope == rightSlope;
      if (lim) limit.add(xs[j]);
      if (cont) continuous.add(xs[j]);
      if (diff) {
        differentiable.add(xs[j]);
      } else {
        nondiff.add(xs[j]);
      }
    }
    return (
      limit: limit,
      continuous: continuous,
      differentiable: differentiable,
      nondiff: nondiff,
    );
  }

  static MathProblem _piecewiseNondifferentiablePoints(Random random) {
    final mode = random.nextInt(4);
    final graph = _pieceVariant(random);
    final status = _pieceStatus(graph);
    final extras = _pieceGraph(graph);
    final signature = [
      for (var i = 1; i <= 5; i++)
        'x=${_fmt(i - 3)}:${graph.fc[i] == null ? '없음' : _fmt(graph.fc[i]!)}',
    ].join(', ');
    if (mode == 0) {
      return _numberMc(
        typeId: 'd04_piece_nd_points',
        stem:
            '오른쪽 구간별 함수 그래프의 채운점 정보는 $signature이다. x=−2, −1, 0, 1, 2 중 미분가능하지 않은 점의 개수는?',
        correct: status.nondiff.length,
        explanation:
            '각 경계에서 연속을 먼저 확인하고 좌우 기울기를 비교한다. 미분가능하지 않은 점은 ${_rootList([...status.nondiff])}이고 ${status.nondiff.length}개이다.',
        geometryExtras: extras,
      );
    }
    if (mode == 1) {
      final sum = status.nondiff.fold<int>(0, (a, b) => a + b);
      return _numberMc(
        typeId: 'd04_piece_nd_points',
        stem:
            '오른쪽 구간별 함수 그래프의 채운점 정보는 $signature이다. x=−2, −1, 0, 1, 2 중 미분가능하지 않은 모든 x의 합은?',
        correct: sum,
        explanation:
            '불연속인 점과 연속이지만 좌우 기울기가 다른 점을 모으면 ${_rootList([...status.nondiff])}이다. 합은 ${_fmt(sum)}이다.',
        geometryExtras: extras,
      );
    }
    if (mode == 2) {
      final target = -2 + random.nextInt(5);
      final inLim = status.limit.contains(target);
      final inCont = status.continuous.contains(target);
      final inDiff = status.differentiable.contains(target);
      return _mc(
        typeId: 'd04_piece_nd_points',
        stem: '오른쪽 그래프의 채운점 정보는 $signature이다. x=${_fmt(target)}의 판정으로 옳은 것은?',
        options: _uniqueOptions(
          '극한 ${inLim ? '존재' : '없음'}, ${inCont ? '연속' : '불연속'}, ${inDiff ? '미분가능' : '미분가능하지 않음'}',
          const [
            '극한 없음, 연속, 미분가능',
            '극한 존재, 불연속, 미분가능',
            '극한 없음, 불연속, 미분가능',
            '극한 존재, 연속, 미분가능',
            '극한 존재, 연속, 미분가능하지 않음',
            '극한 존재, 불연속, 미분가능하지 않음',
            '극한 없음, 불연속, 미분가능하지 않음',
          ],
        ),
        explanation: '좌우 파편의 끝값, 채운점, 좌우 기울기를 차례로 비교하면 첫 번째 보기의 판정이 맞다.',
        geometryExtras: extras,
      );
    }
    final total = status.continuous.length + status.differentiable.length;
    return _numberMc(
      typeId: 'd04_piece_nd_points',
      stem: '오른쪽 그래프의 채운점 정보는 $signature이다. 연속인 점의 개수와 미분가능한 점의 개수를 더한 값은?',
      correct: total,
      explanation:
          '연속인 점은 ${status.continuous.length}개, 미분가능한 점은 ${status.differentiable.length}개이므로 합은 $total이다. 이 합에서는 같은 점을 두 항목에서 각각 센다.',
      geometryExtras: extras,
    );
  }

  static const _rateShapeNames = <String>[
    '아래로 볼록',
    '위로 볼록',
    '삼차',
    '증가한 뒤 감소',
    '수평접선 포함',
    '음수 기울기 포함',
    '원점이 곡선 위',
    '구간 양끝의 y값이 같음',
  ];

  static double _rateFunction(int shape, double x) => switch (shape) {
    0 => x * x,
    1 => -x * x + 4,
    2 => x * x * x - 3 * x,
    3 => -(x - 1) * (x - 1) + 3,
    4 => (x - 1) * (x - 1) + 1,
    5 => -x * x - 2 * x + 3,
    6 => x * x + x,
    _ => x * (x - 1) * (x - 2),
  };

  static double _rateDerivative(int shape, double x) => switch (shape) {
    0 => 2 * x,
    1 => -2 * x,
    2 => 3 * x * x - 3,
    3 => -2 * (x - 1),
    4 => 2 * (x - 1),
    5 => -2 * x - 2,
    6 => 2 * x + 1,
    _ => 3 * x * x - 6 * x + 2,
  };

  static (double, double, double) _rateCoordinates(int shape) =>
      switch (shape) {
        0 => (-1, 2, 0),
        1 => (-2, 1, 0),
        2 => (-2, 2, 0),
        3 => (-1, 3, 1),
        4 => (0, 2, 1),
        5 => (-1, 1, 0),
        6 => (0, 2, 1),
        _ => (0, 2, 1),
      };

  static _DerivativeRateModel _rateModel(
    Random random, {
    bool withComparison = false,
  }) {
    final shape = random.nextInt(_rateShapeNames.length);
    final (a, b, c) = _rateCoordinates(shape);
    final baseShift = -2 + random.nextInt(5);
    final comparisonShift = withComparison ? 1 + random.nextInt(4) : 0;
    double f(double x) => _rateFunction(shape, x) + baseShift;
    final curve = <RateGraphPoint>[
      for (var i = -30; i <= 30; i++) RateGraphPoint(i / 10, f(i / 10)),
    ];
    final comparison = withComparison
        ? <RateGraphPoint>[
            for (var i = -30; i <= 30; i++)
              RateGraphPoint(i / 10, f(i / 10) + comparisonShift),
          ]
        : const <RateGraphPoint>[];
    return _DerivativeRateModel(
      id: 'rate_shape_${shape + 1}',
      name: _rateShapeNames[shape],
      curve: curve,
      comparisonCurve: comparison,
      a: a,
      b: b,
      c: c,
      fa: f(a),
      fb: f(b),
      fc: f(c),
      mA: _rateDerivative(shape, a),
      mB: _rateDerivative(shape, b),
      mC: _rateDerivative(shape, c),
      shift: comparisonShift,
    );
  }

  static String _rateNumber(double value) {
    if ((value - value.round()).abs() < 0.000001) {
      return _fmt(value.round());
    }
    // 소수 대신 기약분수로 적는다(분모 12 이하에서 찾는다).
    for (var denominator = 2; denominator <= 12; denominator++) {
      final numerator = value * denominator;
      if ((numerator - numerator.round()).abs() < 0.000001) {
        return _fractionText(numerator.round(), denominator);
      }
    }
    final text = value
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
    return text.startsWith('-') ? '−${text.substring(1)}' : text;
  }

  static String _ratePoint(String name, double x, double y) =>
      '$name(${_rateNumber(x)}, ${_rateNumber(y)})';

  static List<String> _rateNumericOptions(double correct) {
    final values = <String>[_rateNumber(correct)];
    for (final delta in const <double>[1, -1, 2, -2, 3, -3, 0.5, -0.5]) {
      final value = _rateNumber(correct + delta);
      if (!values.contains(value)) values.add(value);
      if (values.length == 5) break;
    }
    return values;
  }

  static String _rateOrderText(Map<String, double> rates) {
    final entries = rates.entries.toList()
      ..sort((left, right) => left.value.compareTo(right.value));
    return entries.map((entry) => entry.key).join('<');
  }

  static MathProblem _secantTangentComparison(Random random) {
    final model = _rateModel(random);
    final mode = random.nextInt(4);
    final secant = model.secant;
    final originA = model.a == 0 ? null : model.fa / model.a;
    final points =
        '${_ratePoint('A', model.a, model.fa)}, ${_ratePoint('B', model.b, model.fb)}';
    if (mode == 0) {
      return _mc(
        typeId: 'd05_secant_tangent',
        stem: '오른쪽 ${model.name} 그래프에서 $points이다. 할선 AB의 기울기는?',
        options: _rateNumericOptions(secant),
        explanation:
            '할선의 기울기는 두 점의 y값 변화량을 x값 변화량으로 나눈 값이므로 ${_rateNumber(secant)}이다.',
        geometryExtras: model.extras(flags: 'pointA,pointB,secant'),
      );
    }
    if (mode == 1) {
      return _mc(
        typeId: 'd05_secant_tangent',
        stem:
            '오른쪽 ${model.name} 그래프에서 $points이다. 점 A에서의 접선 기울기와 할선 AB의 기울기를 비교한 것으로 옳은 것은?',
        options: _uniqueOptions(
          model.mA < secant
              ? "f′(${_rateNumber(model.a)})<할선 AB의 기울기"
              : model.mA > secant
              ? "할선 AB의 기울기<f′(${_rateNumber(model.a)})"
              : "f′(${_rateNumber(model.a)})=할선 AB의 기울기",
          [
            "f′(${_rateNumber(model.a)})=f(${_rateNumber(model.a)})",
            '두 직선은 서로 다르므로 기울기를 비교할 수 없다.',
            '점 A의 y좌표가 접선의 기울기이다.',
            '할선 AB의 기울기는 항상 양수이다.',
            '접선과 할선은 언제나 같은 직선이다.',
          ],
        ),
        explanation:
            '접선의 기울기는 ${_rateNumber(model.mA)}, 할선 AB의 기울기는 ${_rateNumber(secant)}이다. 직선이 달라도 기울기는 계산해 비교할 수 있다.',
        geometryExtras: model.extras(flags: 'pointA,pointB,secant,tangentA'),
      );
    }
    if (mode == 2 && originA != null) {
      return _mc(
        typeId: 'd05_secant_tangent',
        stem:
            '오른쪽 ${model.name} 그래프에서 ${_ratePoint('A', model.a, model.fa)}이다. 직선 OA의 기울기와 점 A에서의 접선 기울기를 비교한 것으로 옳은 것은?',
        options: _uniqueOptions(
          originA < model.mA
              ? '직선 OA의 기울기<점 A에서의 접선 기울기'
              : originA > model.mA
              ? '점 A에서의 접선 기울기<직선 OA의 기울기'
              : '두 기울기는 같다.',
          [
            '점 A의 x좌표가 두 기울기이다.',
            '점 A의 y좌표가 두 기울기이다.',
            '원점을 지나면 기울기는 항상 1이다.',
            '접선이 아니므로 직선 OA의 기울기는 정의되지 않는다.',
            '두 직선이 다르면 기울기는 반드시 다르다.',
          ],
        ),
        explanation:
            '직선 OA의 기울기는 f(a)/a=${_rateNumber(originA)}이고 접선의 기울기는 f′(a)=${_rateNumber(model.mA)}이다.',
        geometryExtras: model.extras(flags: 'pointA,originA,tangentA'),
      );
    }
    return _mc(
      typeId: 'd05_secant_tangent',
      stem: '오른쪽 ${model.name} 그래프에서 $points이다. 표시된 직선들을 읽는 방법으로 옳은 것은?',
      options: const [
        '할선은 서로 다른 두 점을 지나고, 접선은 한 점에서의 순간변화율을 나타낸다.',
        '할선의 기울기는 한 점의 y좌표만으로 정한다.',
        '접선의 기울기는 접점의 함수값과 항상 같다.',
        '원점 연결선과 접선은 언제나 같은 직선이다.',
        '서로 다른 두 직선의 기울기는 같을 수 없다.',
      ],
      explanation: '할선은 두 점 사이의 평균변화율, 접선은 한 점에서의 순간변화율을 나타낸다.',
      geometryExtras: model.extras(flags: 'pointA,pointB,secant,tangentA'),
    );
  }

  static MathProblem _shiftInvariance(Random random) {
    final model = _rateModel(random, withComparison: true);
    final mode = random.nextInt(4);
    final gFa = model.fa + model.shift;
    final gFb = model.fb + model.shift;
    final averageF = model.secant;
    final originF = model.a == 0 ? null : model.fa / model.a;
    final originG = model.a == 0 ? null : gFa / model.a;
    if (mode == 0) {
      return _mc(
        typeId: 'd05_shift_invariance',
        stem: 'g(x)=f(x)+${model.shift}일 때, 오른쪽 두 그래프의 관계에 대한 설명으로 옳은 것은?',
        options: const [
          '같은 x에서 두 그래프의 접선 기울기는 같다.',
          'g의 모든 접선 기울기는 f보다 크다.',
          'g의 모든 할선 기울기는 f보다 작다.',
          '위로 평행이동하면 x좌표도 함께 변한다.',
          '위로 평행이동하면 함수의 증가·감소가 뒤바뀐다.',
        ],
        explanation: '상수를 더한 평행이동은 y좌표만 바꾸므로 같은 x에서 접선과 할선의 기울기는 그대로이다.',
        geometryExtras: model.extras(
          flags: 'pointA,pointB,tangentA,shiftPoints',
        ),
      );
    }
    if (mode == 1) {
      final averageG = (gFb - gFa) / (model.b - model.a);
      return _mc(
        typeId: 'd05_shift_invariance',
        stem:
            '구간 [${_rateNumber(model.a)}, ${_rateNumber(model.b)}]에서 f와 g=f+${model.shift}의 평균변화율을 비교한 것은?',
        options: _uniqueOptions('두 평균변화율은 모두 ${_rateNumber(averageF)}로 같다.', [
          'g의 평균변화율이 ${model.shift}만큼 크다.',
          'f의 평균변화율이 ${model.shift}만큼 크다.',
          '두 평균변화율의 합은 ${_rateNumber(averageF + averageG)}이다.',
          '평행이동 뒤에는 평균변화율을 구할 수 없다.',
          '두 평균변화율은 부호가 반대이다.',
        ]),
        explanation:
            '양 끝의 함수값에 같은 수를 더하면 변화량에서 상수가 소거되므로 두 평균변화율은 ${_rateNumber(averageF)}로 같다.',
        geometryExtras: model.extras(flags: 'pointA,pointB,secant,shiftPoints'),
      );
    }
    if (mode == 2 && originF != null && originG != null) {
      return _mc(
        typeId: 'd05_shift_invariance',
        stem: '점 A에서 원점과 이은 직선의 기울기를 f와 g=f+${model.shift}에 대해 비교한 것은?',
        options: _uniqueOptions(
          originF < originG ? 'g의 원점 연결선 기울기가 더 크다.' : 'f의 원점 연결선 기울기가 더 크다.',
          [
            '두 원점 연결선의 기울기는 같다.',
            '평행이동하면 원점도 함께 이동하므로 비교할 수 없다.',
            '두 기울기는 모두 접선의 기울기와 같다.',
            '두 기울기는 항상 0이다.',
            '상수만 더했으므로 두 y절편이 같다.',
          ],
        ),
        explanation:
            '원점은 움직이지 않으므로 기울기는 각각 ${_rateNumber(originF)}, ${_rateNumber(originG)}이다. 접선·할선과 달리 원점 연결선의 기울기는 달라질 수 있다.',
        geometryExtras: model.extras(
          flags: 'pointA,originA,originShiftA,shiftPoints',
        ),
      );
    }
    return _mc(
      typeId: 'd05_shift_invariance',
      stem: '함수의 그래프를 위로 평행이동할 때 변하지 않는 것만을 고른 것은?',
      options: const [
        '접선의 기울기와 같은 구간의 평균변화율',
        '함수값과 y절편',
        '원점과 그래프 위 점을 이은 직선의 기울기',
        '모든 점의 y좌표와 함수값',
        '그래프와 x축의 교점',
      ],
      explanation: '상수를 더하면 y좌표는 변하지만 y값의 차와 미분계수는 변하지 않는다.',
      geometryExtras: model.extras(
        flags: 'pointA,pointB,tangentA,secant,shiftPoints',
      ),
    );
  }

  static MathProblem _rateInformationSufficiency(Random random) {
    final model = _rateModel(random);
    final mode = random.nextInt(4);
    final x = _rateNumber(model.a);
    if (mode == 0) {
      return _mc(
        typeId: 'd05_info_sufficiency',
        stem:
            '오른쪽 ${model.name} 그래프의 ${_ratePoint('A', model.a, model.fa)}에서 미분계수 f′($x)를 하나로 정하는 데 충분한 정보는?',
        options: const [
          '점 A와 그 접선 위의 서로 다른 한 점의 좌표',
          '점 A의 y좌표만',
          '점 A와 다른 곡선 위 점의 y좌표만',
          '함수의 정의역만',
          '점 A를 지나는 모든 할선의 개수만',
        ],
        explanation: '접선 위의 서로 다른 두 점을 알면 접선의 기울기, 곧 미분계수를 정할 수 있다.',
        geometryExtras: model.extras(flags: 'pointA,tangentA'),
      );
    }
    if (mode == 1) {
      return _mc(
        typeId: 'd05_info_sufficiency',
        stem:
            '${_ratePoint('A', model.a, model.fa)}의 좌표만 주어졌을 때 f′($x)에 대한 판단으로 옳은 것은?',
        options: const [
          '점 하나의 좌표만으로는 접선의 기울기를 하나로 정할 수 없다.',
          '점 A의 y좌표가 곧 미분계수이다.',
          '점 A의 x좌표가 곧 미분계수이다.',
          '원점과 A를 이은 직선의 기울기가 언제나 미분계수이다.',
          '함수값이 주어졌으므로 미분계수는 반드시 0이다.',
        ],
        explanation: '한 점을 지나는 직선은 여러 개이므로 접선 방향이나 접선 위 다른 점이 더 필요하다.',
        geometryExtras: model.extras(flags: 'pointA'),
      );
    }
    if (mode == 2) {
      final tangentPointX = model.a + 1;
      final tangentPointY = model.fa + model.mA;
      return _mc(
        typeId: 'd05_info_sufficiency',
        stem:
            '점 A에서의 접선이 (${_rateNumber(tangentPointX)}, ${_rateNumber(tangentPointY)})를 지난다. f′($x)는?',
        options: _rateNumericOptions(model.mA),
        explanation:
            '접선 위 두 점의 좌표로 기울기를 구하면 ${_rateNumber(model.mA)}이므로 f′($x)=${_rateNumber(model.mA)}이다.',
        geometryExtras: model.extras(flags: 'pointA,tangentA'),
      );
    }
    return _mc(
      typeId: 'd05_info_sufficiency',
      stem:
          '오른쪽 ${model.name} 그래프에서 ${_ratePoint('A', model.a, model.fa)}, ${_ratePoint('B', model.b, model.fb)}이다. 할선 AB의 기울기와 f′(${_rateNumber(model.a)})를 모두 구할 때 필요한 정보를 바르게 짝 지은 것은?',
      options: const [
        'A·B의 좌표, 그리고 A에서의 접선 방향',
        'A의 y좌표, 그리고 B의 y좌표',
        'A의 x좌표, 그리고 함수의 이름',
        '그래프의 색, 그리고 정의역의 이름',
        '할선의 길이, 그리고 접선의 길이',
      ],
      explanation: '할선은 A와 B의 좌표가 필요하고, 미분계수는 A에서의 접선 기울기를 정할 정보가 필요하다.',
      geometryExtras: model.extras(flags: 'pointA,pointB,secant,tangentA'),
    );
  }

  static MathProblem _rateOrder(Random random) {
    final model = _rateModel(random);
    final mode = random.nextInt(4);
    final rates = <String, double>{
      'f′(a)': model.mA,
      'f′(b)': model.mB,
      '할선 AB': model.secant,
    };
    final order = _rateOrderText(rates);
    if (mode == 0) {
      return _mc(
        typeId: 'd05_rate_order',
        stem:
            '오른쪽 ${model.name} 그래프에서 ${_ratePoint('A', model.a, model.fa)}, ${_ratePoint('B', model.b, model.fb)}이다. 세 기울기의 대소 관계로 옳은 것은?',
        options: _uniqueOptions(order, [
          'f′(a)<f′(b)<할선 AB',
          'f′(b)<f′(a)<할선 AB',
          '할선 AB<f′(a)<f′(b)',
          '할선 AB<f′(b)<f′(a)',
          'f′(a)=f′(b)=할선 AB',
        ]),
        explanation:
            '각 기울기는 f′(a)=${_rateNumber(model.mA)}, f′(b)=${_rateNumber(model.mB)}, 할선 AB=${_rateNumber(model.secant)}이므로 $order이다.',
        geometryExtras: model.extras(
          flags: 'pointA,pointB,secant,tangentA,tangentB',
        ),
      );
    }
    if (mode == 1) {
      final larger = model.mA > model.mB
          ? 'f′(a)'
          : model.mA < model.mB
          ? 'f′(b)'
          : '두 값';
      return _mc(
        typeId: 'd05_rate_order',
        stem:
            '오른쪽 ${model.name} 그래프에서 ${_ratePoint('A', model.a, model.fa)}, ${_ratePoint('B', model.b, model.fb)}이다. 두 접선 기울기를 비교한 설명으로 옳은 것은?',
        options: _uniqueOptions(
          larger == '두 값' ? '두 접선의 기울기는 같다.' : '$larger가 더 크다.',
          [
            'y좌표가 큰 점의 접선 기울기가 항상 더 크다.',
            '절댓값이 큰 기울기가 항상 더 큰 기울기이다.',
            '두 점을 지나는 할선의 기울기와 두 접선 기울기는 항상 같다.',
            '음수 기울기는 서로 대소를 비교할 수 없다.',
            '접선의 길이가 긴 쪽의 기울기가 더 크다.',
          ],
        ),
        explanation:
            '접선의 기울기를 부호까지 비교하면 f′(a)=${_rateNumber(model.mA)}, f′(b)=${_rateNumber(model.mB)}이다.',
        geometryExtras: model.extras(flags: 'pointA,pointB,tangentA,tangentB'),
      );
    }
    if (mode == 2) {
      final negativeRates = rates.entries
          .where((entry) => entry.value < 0)
          .map((entry) => entry.key)
          .toList();
      final correct = negativeRates.isEmpty
          ? '세 기울기 중 음수인 것은 없다.'
          : '음수인 기울기: ${negativeRates.join(', ')}';
      return _mc(
        typeId: 'd05_rate_order',
        stem:
            '오른쪽 ${model.name} 그래프에서 ${_ratePoint('A', model.a, model.fa)}, ${_ratePoint('B', model.b, model.fb)}이다. 음수인 기울기를 모두 찾은 것은?',
        options: _uniqueOptions(correct, const [
          '음수인 기울기: f′(a)',
          '음수인 기울기: f′(b)',
          '음수인 기울기: 할선 AB',
          '세 기울기가 모두 음수이다.',
          '세 기울기 중 음수인 것은 없다.',
        ]),
        explanation:
            '오른쪽으로 갈수록 내려가는 직선의 기울기가 음수이다. 계산값은 f′(a)=${_rateNumber(model.mA)}, f′(b)=${_rateNumber(model.mB)}, 할선 AB=${_rateNumber(model.secant)}이다.',
        geometryExtras: model.extras(
          flags: 'pointA,pointB,secant,tangentA,tangentB',
        ),
      );
    }
    return _mc(
      typeId: 'd05_rate_order',
      stem:
          '오른쪽 ${model.name} 그래프에서 ${_ratePoint('A', model.a, model.fa)}, ${_ratePoint('B', model.b, model.fb)}이다. 기울기의 대소를 비교할 때 옳은 방법은?',
      options: const [
        '부호를 포함한 실제 기울기 값을 비교한다.',
        '기울기의 절댓값만 비교한다.',
        '직선이 지나는 점의 y좌표만 비교한다.',
        '직선의 길이만 비교한다.',
        '음수 기울기는 모두 같은 값으로 본다.',
      ],
      explanation: '기울기는 방향을 포함한 수이므로 절댓값이 아니라 부호를 포함한 값을 비교해야 한다.',
      geometryExtras: model.extras(
        flags: 'pointA,pointB,secant,tangentA,tangentB',
      ),
    );
  }

  static MathProblem _polynomialPowerRule(Random random) {
    final mode = random.nextInt(5);
    if (mode == 4) {
      final n = 2 + random.nextInt(3);
      final multiplier = _nonZero(random, -6, 6);
      final linear = _nonZero(random, -6, 6);
      final constant = -6 + random.nextInt(13);
      final f =
          '${_fractionCoefficient(multiplier, n, n)}${_signedTerm(linear, 1)}${_signedTerm(constant, 0)}';
      final derivative = <int, int>{n - 1: multiplier, 0: linear};
      final correct = _integerPolynomial(derivative);
      return _mc(
        typeId: 'd06_power_rule',
        stem: '모든 실수에서 f(x)=$f이다. 도함수 f′(x)는?',
        options: _uniqueOptions(correct, [
          _integerPolynomial(<int, int>{n: multiplier, 0: linear}),
          _integerPolynomial(<int, int>{n - 1: multiplier * n, 0: linear}),
          _integerPolynomial(<int, int>{n - 1: multiplier}),
          '$correct${_signedTerm(constant, 0)}',
          _integerPolynomial(<int, int>{n - 1: -multiplier, 0: linear}),
        ]),
        explanation:
            '${_fractionText(multiplier, n)}에 지수 $n을 곱하면 ${_fmt(multiplier)}이 된다. 지수는 하나 줄고 일차항의 도함수는 ${_fmt(linear)}이므로 f′(x)=$correct이다.',
      );
    }

    final degree = 2 + random.nextInt(3);
    final coefficients = <int, int>{
      degree: _nonZero(random, -6, 6),
      for (var power = degree - 1; power >= 0; power--)
        power: -6 + random.nextInt(13),
    };
    if (coefficients.values.where((value) => value != 0).length < 3) {
      coefficients[1] = _nonZero(random, -6, 6);
    }
    final derivative = _differentiateIntegerPolynomial(coefficients);
    final f = _integerPolynomial(coefficients);
    final fPrime = _integerPolynomial(derivative);
    final noLower = <int, int>{
      for (final entry in coefficients.entries)
        if (entry.key > 0) entry.key: entry.value * entry.key,
    };
    final noMultiply = <int, int>{
      for (final entry in coefficients.entries)
        if (entry.key > 0) entry.key - 1: entry.value,
    };
    final keepConstant = <int, int>{
      ...derivative,
      0: (derivative[0] ?? 0) + (coefficients[0] ?? 0),
    };
    if (mode == 0) {
      return _mc(
        typeId: 'd06_power_rule',
        stem: '모든 실수에서 f(x)=$f이다. f′(x)는?',
        options: _uniqueOptions(fPrime, [
          _integerPolynomial(noLower),
          _integerPolynomial(noMultiply),
          _integerPolynomial(keepConstant),
          f,
          _integerPolynomial({
            for (final entry in derivative.entries) entry.key: -entry.value,
          }),
        ]),
        explanation:
            '항마다 지수를 계수에 곱하고 지수를 하나 줄이며 상수항은 0으로 처리하면 f′(x)=$fPrime이다.',
      );
    }
    final a = -3 + random.nextInt(7);
    final value = _evaluateIntegerPolynomial(derivative, a);
    if (mode == 1) {
      return _numberMc(
        typeId: 'd06_power_rule',
        stem: '모든 실수에서 f(x)=$f이다. f′(${_fmt(a)})의 값은?',
        correct: value,
        explanation:
            '먼저 f′(x)=$fPrime을 구한 뒤 x=${_fmt(a)}를 대입하면 ${_fmt(value)}이다.',
      );
    }
    if (mode == 2) {
      return _mc(
        typeId: 'd06_power_rule',
        stem: '모든 실수에서 f(x)=$f이다. f′(x)와 f′(${_fmt(a)})를 순서대로 바르게 나열한 것은?',
        options: _uniqueOptions('$fPrime, ${_fmt(value)}', [
          '$f, ${_fmt(value)}',
          '${_integerPolynomial(noMultiply)}, ${_fmt(value)}',
          '$fPrime, ${_fmt(value + 1)}',
          '${_integerPolynomial(noLower)}, ${_fmt(value)}',
          '$fPrime, ${_fmt(-value)}',
        ]),
        explanation:
            '도함수는 f′(x)=$fPrime이고, 여기에 x=${_fmt(a)}를 넣으면 f′(${_fmt(a)})=${_fmt(value)}이다.',
      );
    }
    final nonZeroTerms = derivative.values.where((value) => value != 0).length;
    final derivativeDegree = derivative.keys
        .where((power) => derivative[power] != 0)
        .fold<int>(0, (best, power) => power > best ? power : best);
    return _mc(
      typeId: 'd06_power_rule',
      stem: '모든 실수에서 f(x)=$f이다. f′(x)의 차수와 0이 아닌 항의 개수를 순서대로 나타낸 것은?',
      options: _uniqueOptions('$derivativeDegree차, $nonZeroTerms개', [
        '$degree차, $nonZeroTerms개',
        '$derivativeDegree차, ${nonZeroTerms + 1}개',
        '${(derivativeDegree - 1).clamp(0, 4)}차, $nonZeroTerms개',
        '$degree차, ${nonZeroTerms + 1}개',
        '0차, 1개',
      ]),
      explanation:
          'f′(x)=$fPrime이므로 차수는 $derivativeDegree차이고 0이 아닌 항은 $nonZeroTerms개이다.',
    );
  }

  static MathProblem _polynomialErrorCorrection(Random random) {
    final mode = random.nextInt(4);
    final a = _nonZero(random, -5, 5);
    final b = _nonZero(random, -6, 6);
    final c = 2 + random.nextInt(9);
    if (mode == 0) {
      final f = _integerPolynomial({3: a, 1: b, 0: c});
      final correct = _integerPolynomial({2: 3 * a, 0: b});
      final wrong = '$correct+${c.abs()}';
      return _mc(
        typeId: 'd06_fix_error',
        stem: '모든 실수에서 f(x)=$f이다. 한 학생이 f′(x)=$wrong으로 구했다. 올바르게 고친 것은?',
        options: _uniqueOptions(correct, [
          wrong,
          _integerPolynomial({2: a, 0: b}),
          _integerPolynomial({3: 3 * a, 0: b}),
          _integerPolynomial({2: 3 * a}),
          _integerPolynomial({2: -3 * a, 0: b}),
        ]),
        explanation:
            '상수항 ${_fmt(c)}의 도함수는 0이다. 일차항의 도함수 ${_fmt(b)}는 남으므로 f′(x)=$correct이다.',
      );
    }
    if (mode == 1) {
      final f = _integerPolynomial({4: a, 2: b, 0: c});
      final correct = _integerPolynomial({3: 4 * a, 1: 2 * b});
      final wrong = _integerPolynomial({4: 4 * a, 2: 2 * b});
      return _mc(
        typeId: 'd06_fix_error',
        stem: 'f(x)=$f를 미분하여 $wrong을 얻었다. 이 풀이의 오류를 바르게 설명한 것은?',
        options: _uniqueOptions('지수를 계수에 곱했지만 지수를 하나 줄이지 않았다.', [
          '상수항을 미분하지 않은 것이 유일한 오류이다.',
          '각 항의 계수에 지수를 곱하지 않았다.',
          '일차항의 도함수를 0으로 처리했다.',
          '도함수를 구하기 전에 x=0을 대입했다.',
          '다항함수는 항별로 미분할 수 없다.',
        ]),
        explanation:
            '거듭제곱을 미분하면 지수를 계수에 곱한 뒤 지수를 하나 줄여야 한다. 올바른 도함수는 $correct이다.',
      );
    }
    if (mode == 2) {
      final f = _integerPolynomial({3: a, 1: b});
      final correct = _integerPolynomial({2: 3 * a, 0: b});
      final wrong = _integerPolynomial({2: a, 0: b});
      return _mc(
        typeId: 'd06_fix_error',
        stem: '모든 실수에서 f(x)=$f이다. f′(x)=$wrong이라는 풀이를 바로잡은 도함수는?',
        options: _uniqueOptions(correct, [
          wrong,
          _integerPolynomial({3: 3 * a, 0: b}),
          _integerPolynomial({2: 3 * a, 1: b}),
          _integerPolynomial({2: a * a, 0: b}),
          _integerPolynomial({2: -3 * a, 0: b}),
        ]),
        explanation:
            '${_fmt(a)}x³을 미분할 때 지수 3을 계수에 곱해야 하므로 첫 항은 ${_fmt(3 * a)}x²이다. 따라서 f′(x)=$correct이다.',
      );
    }
    final point = -2 + random.nextInt(5);
    final f = _integerPolynomial({3: a, 1: b, 0: c});
    final derivative = <int, int>{2: 3 * a, 0: b};
    final value = _evaluateIntegerPolynomial(derivative, point);
    return _numberMc(
      typeId: 'd06_fix_error',
      stem: 'f(x)=$f에서 상수항을 도함수에 남긴 잘못을 고쳤을 때 f′(${_fmt(point)})의 값은?',
      correct: value,
      explanation:
          '상수항은 없애고 f′(x)=${_integerPolynomial(derivative)}로 고친 뒤 x=${_fmt(point)}를 넣으면 ${_fmt(value)}이다.',
    );
  }

  static MathProblem _polynomialConstantCondition(Random random) {
    final mode = random.nextInt(4);
    if (mode == 0) {
      final p = -4 + random.nextInt(5);
      final q = p + 2 * (1 + random.nextInt(3));
      final a = -3 * (p + q) ~/ 2;
      final b = 3 * p * q;
      return _numberMc(
        typeId: 'd06_const_cond',
        stem:
            'f(x)=x³+ax²+bx에서 f′(${_fmt(p)})=f′(${_fmt(q)})=0이다. 상수 a, b에 대하여 a+b의 값은?',
        correct: a + b,
        explanation:
            'f′(x)=3(x−(${_fmt(p)}))(x−(${_fmt(q)}))이므로 2a=−3(${_fmt(p + q)}), b=3·${_fmt(p)}·${_fmt(q)}이다. 따라서 a+b=${_fmt(a + b)}이다.',
      );
    }
    if (mode == 1) {
      final a = _nonZero(random, -4, 4);
      final b = _nonZero(random, -5, 5);
      final c = -3 + random.nextInt(7);
      final m = _nonZero(random, -2, 2);
      final slope = 2 * a * m + b;
      final value = a * m * m + b * m + c;
      return _mc(
        typeId: 'd06_const_cond',
        stem:
            'f(x)=ax²+bx${_signedTerm(c, 0)}이고 f′(${_fmt(m)})=${_fmt(slope)}, f(${_fmt(m)})=${_fmt(value)}이다. (a,b)로 옳은 것은?',
        options: _uniqueOptions('(${_fmt(a)}, ${_fmt(b)})', [
          '(${_fmt(b)}, ${_fmt(a)})',
          '(${_fmt(-a)}, ${_fmt(b)})',
          '(${_fmt(a)}, ${_fmt(-b)})',
          '(${_fmt(a + 1)}, ${_fmt(b - 1)})',
          '(${_fmt(a - 1)}, ${_fmt(b + 1)})',
        ]),
        explanation:
            'f′(x)=2ax+b에 미분계수 조건을, 원래 식에 함숫값 조건을 넣어 연립하면 a=${_fmt(a)}, b=${_fmt(b)}이다.',
      );
    }
    final a = _nonZero(random, -4, 4);
    final b = _nonZero(random, -5, 5);
    final c = -4 + random.nextInt(9);
    final atOne = 3 + 2 * a + b;
    if (mode == 2) {
      final correct = _integerPolynomial({3: 1, 2: a, 1: b, 0: c});
      return _mc(
        typeId: 'd06_const_cond',
        stem:
            'f(x)=x³+ax²+bx+c이고 f(0)=${_fmt(c)}, f′(0)=${_fmt(b)}, f′(1)=${_fmt(atOne)}이다. f(x)는?',
        options: _uniqueOptions(correct, [
          _integerPolynomial({3: 1, 2: b, 1: a, 0: c}),
          _integerPolynomial({3: 1, 2: -a, 1: b, 0: c}),
          _integerPolynomial({3: 1, 2: a, 1: -b, 0: c}),
          _integerPolynomial({3: 1, 2: a, 1: b, 0: -c}),
          _integerPolynomial({3: 1, 2: a + 1, 1: b - 2, 0: c}),
          _integerPolynomial({3: 1, 2: a, 1: b, 0: c + 7}),
          _integerPolynomial({3: 1, 2: a, 1: b, 0: c + 8}),
          _integerPolynomial({3: 1, 2: a, 1: b, 0: c + 9}),
          _integerPolynomial({3: 1, 2: a, 1: b, 0: c + 10}),
        ]),
        explanation:
            'f(0)에서 c, f′(0)에서 b를 정하고 f′(1)=3+2a+b에 넣어 a를 정하면 f(x)=$correct이다.',
      );
    }
    return _mc(
      typeId: 'd06_const_cond',
      stem:
          'f(x)=x³+ax²+bx+c에 조건 f(0)=${_fmt(c)}, f′(0)=${_fmt(b)}, f′(1)=${_fmt(atOne)}가 주어졌다. 이 조건으로 값이 하나로 정해지는 상수의 개수는?',
      options: const ['3개', '0개', '1개', '2개', '4개'],
      explanation:
          '첫 조건은 c, 둘째 조건은 b, 셋째 조건은 a를 차례로 하나씩 정하므로 a, b, c 세 상수가 모두 정해진다.',
    );
  }

  static MathProblem _manyFactorDerivative(Random random) {
    final count = 4 + random.nextInt(3);
    final candidates = <int>[for (var value = -3; value <= 4; value++) value]
      ..shuffle(random);
    final roots = candidates.take(count).toList()..sort();
    final rootIndex = random.nextInt(roots.length);
    final a = roots[rootIndex];
    final derivativeValue = roots
        .where((root) => root != a)
        .fold<int>(1, (product, root) => product * (a - root));
    final f = roots.map(_linearFactor).join();
    final mode = random.nextInt(4);
    if (mode == 0) {
      return _numberMc(
        typeId: 'd06_many_factors',
        stem: '모든 실수에서 f(x)=$f이다. f′(${_fmt(a)})의 값은?',
        correct: derivativeValue,
        explanation:
            '인수 ${_linearFactor(a)}를 하나 떼어 내고 나머지 인수에 x=${_fmt(a)}를 넣어 곱하면 ${_fmt(derivativeValue)}이다.',
      );
    }
    final substitution = roots
        .where((root) => root != a)
        .map((root) => '(${_fmt(a)}−${_fmt(root)})')
        .join();
    if (mode == 1) {
      return _mc(
        typeId: 'd06_many_factors',
        stem: 'f(x)=$f에서 평균변화율의 정의로 f′(${_fmt(a)})를 구할 때 남는 식으로 옳은 것은?',
        options: _uniqueOptions(substitution, [
          '0',
          roots.map((root) => '(${_fmt(a)}−${_fmt(root)})').join(),
          roots
              .where((root) => root != a)
              .map((root) => '(x−${_fmt(root)})')
              .join(),
          '${_fmt(count)}$substitution',
          roots
              .where((root) => root != a)
              .map((root) => '(${_fmt(root)}−${_fmt(a)})')
              .join(),
        ]),
        explanation:
            'f(${_fmt(a)})=0이고 x−(${_fmt(a)})를 약분한 뒤 x→${_fmt(a)}로 보내므로 남는 값은 $substitution이다.',
      );
    }
    if (mode == 2) {
      return _mc(
        typeId: 'd06_many_factors',
        stem:
            'f(x)=$f에서 f(${_fmt(a)})=0인데도 f′(${_fmt(a)})가 0일 필요가 없는 이유로 옳은 것은?',
        options: const [
          '평균변화율에서 x−a 인수 하나가 약분되어 나머지 인수의 값이 남기 때문이다.',
          '함숫값과 미분계수는 언제나 서로 같은 수이기 때문이다.',
          '근에서는 평균변화율의 분모도 0이므로 무조건 0으로 정하기 때문이다.',
          '인수가 네 개 이상이면 모든 근에서 미분계수가 1이기 때문이다.',
          '곱으로 주어진 함수는 미분계수를 구할 수 없기 때문이다.',
        ],
        explanation:
            'f(x)−f(a)를 x−a로 나눌 때 그 인수 하나가 약분되고, 나머지 인수에 x=a를 넣은 곱이 남는다.',
      );
    }
    return _mc(
      typeId: 'd06_many_factors',
      stem:
          'f(x)=$f에 대하여 “f(${_fmt(a)})=0이므로 f′(${_fmt(a)})=0이다.”라는 풀이를 바르게 고친 것은?',
      options: _uniqueOptions(
        '나머지 인수의 값을 곱하면 f′(${_fmt(a)})=${_fmt(derivativeValue)}이다.',
        [
          '함숫값이 0이므로 미분계수도 0이라는 결론이 맞다.',
          '근의 개수 $count를 곱해 f′(${_fmt(a)})=${_fmt(count)}이다.',
          '모든 인수에 x=0을 넣어 미분계수를 구한다.',
          '인수 하나만 미분하여 항상 1로 정한다.',
          '전개하지 않으면 미분계수를 구할 수 없다.',
        ],
      ),
      explanation:
          '함숫값과 미분계수는 다른 정보이다. 정의에서 ${_linearFactor(a)}를 약분하면 f′(${_fmt(a)})=${_fmt(derivativeValue)}이다.',
    );
  }

  static MathProblem _fractionCoefficientDerivative(Random random) {
    final mode = random.nextInt(5);
    if (mode == 4) {
      final shift = 1 + random.nextInt(4);
      final point = -2 + random.nextInt(5);
      final value = 12 * shift * point;
      return _numberMc(
        typeId: 'd06_fraction_coeff',
        stem:
            'f(x)=(x+$shift)³−(x−$shift)³이다. 곱의 미분 공식 없이 전개·정리하여 구한 f′(${_fmt(point)})의 값은?',
        correct: value,
        explanation:
            '전개하면 f(x)=${6 * shift}x²+${2 * shift * shift * shift}이므로 f′(x)=${12 * shift}x이다. 따라서 f′(${_fmt(point)})=${_fmt(value)}이다.',
      );
    }
    final k = 1 + random.nextInt(3);
    final p = -4 + random.nextInt(6);
    var q = p + 1 + random.nextInt(5);
    if (q == p) q++;
    final c = -3 + random.nextInt(7);
    final f = _rationalPolynomial([
      [k, 3, 3],
      [-k * (p + q), 2, 2],
      [k * p * q, 1, 1],
      [c, 1, 0],
    ]);
    final derivative = _integerPolynomial({
      2: k,
      1: -k * (p + q),
      0: k * p * q,
    });
    if (mode == 0) {
      return _numberMc(
        typeId: 'd06_fraction_coeff',
        stem: '모든 실수에서 f(x)=$f이다. f′(x)=0을 만족하는 모든 x의 값의 합은?',
        correct: p + q,
        explanation:
            'f′(x)=$derivative=$k(x−(${_fmt(p)}))(x−(${_fmt(q)}))이므로 두 근의 합은 ${_fmt(p + q)}이다.',
      );
    }
    if (mode == 1) {
      return _mc(
        typeId: 'd06_fraction_coeff',
        stem: '모든 실수에서 f(x)=$f이다. f′(x)는?',
        options: _uniqueOptions(derivative, [
          _integerPolynomial({2: 3 * k, 1: -k * (p + q), 0: k * p * q}),
          _integerPolynomial({3: k, 2: -k * (p + q), 1: k * p * q}),
          _integerPolynomial({2: k, 1: -2 * k * (p + q), 0: k * p * q}),
          _integerPolynomial({2: k, 1: -k * (p + q)}),
          _integerPolynomial({2: -k, 1: k * (p + q), 0: -k * p * q}),
        ]),
        explanation: '분수 계수에도 지수를 곱하고 하나 줄이면 f′(x)=$derivative이다.',
      );
    }
    final point = -3 + random.nextInt(7);
    final value = k * (point - p) * (point - q);
    if (mode == 2) {
      return _numberMc(
        typeId: 'd06_fraction_coeff',
        stem: '모든 실수에서 f(x)=$f이다. f′(${_fmt(point)})의 값은?',
        correct: value,
        explanation:
            'f′(x)=$k(x−(${_fmt(p)}))(x−(${_fmt(q)}))에 x=${_fmt(point)}를 넣으면 ${_fmt(value)}이다.',
      );
    }
    return _mc(
      typeId: 'd06_fraction_coeff',
      stem: 'f(x)=$f의 도함수를 구할 때 분수 계수를 없애려고 원래 계수를 버린 풀이를 바르게 고친 것은?',
      options: _uniqueOptions('분수 계수에 지수를 곱해 약분한 뒤 f′(x)=$derivative로 정리한다.', [
        '분수 계수인 항은 미분할 수 없으므로 모두 지운다.',
        '분모만 미분하여 각 항의 분모를 하나씩 줄인다.',
        '지수만 하나 줄이고 계수에는 지수를 곱하지 않는다.',
        '분수 계수를 모두 1로 바꾼 뒤 미분한다.',
        '상수항만 남기고 나머지 항을 지운다.',
      ]),
      explanation: '계수가 분수여도 거듭제곱 규칙은 같다. 지수를 곱하면서 약분하면 f′(x)=$derivative이다.',
    );
  }

  static MathProblem _productBasic(Random random) {
    final mode = random.nextInt(4);
    final p = _nonZero(random, -4, 4);
    final q = -5 + random.nextInt(11);
    final r = _nonZero(random, -3, 3);
    final s = -4 + random.nextInt(9);
    final t = -5 + random.nextInt(11);
    final u = _linear(p, q);
    final v = _quadratic(r, s, t);
    final derivative = <int, int>{
      2: 3 * p * r,
      1: 2 * (p * s + q * r),
      0: p * t + q * s,
    };
    final correct = _integerPolynomial(derivative);
    if (mode == 0) {
      return _mc(
        typeId: 'd07_product_basic',
        stem: '모든 실수에서 F(x)=($u)($v)이다. F′(x)는?',
        options: _uniqueOptions(correct, [
          _integerPolynomial({1: p * (2 * r), 0: p * s}),
          _integerPolynomial({1: 2 * r, 0: s}),
          _integerPolynomial({2: 2 * p * r, 1: p * s + q * r, 0: q * t}),
          _integerPolynomial({
            2: -3 * p * r,
            1: 2 * (p * s + q * r),
            0: p * t + q * s,
          }),
          '$correct+1',
        ]),
        explanation:
            'F′(x)=$p($v)+($u)(${_integerPolynomial({1: 2 * r, 0: s})})이고, 정리하면 $correct이다.',
      );
    }
    final a = -3 + random.nextInt(7);
    final ua = p * a + q;
    final up = p;
    final va = r * a * a + s * a + t;
    final vp = 2 * r * a + s;
    final value = up * va + ua * vp;
    if (mode == 1) {
      return _numberMc(
        typeId: 'd07_product_basic',
        stem: 'F(x)=($u)($v)일 때 F′(${_fmt(a)})의 값은?',
        correct: value,
        explanation:
            'u(${_fmt(a)})=${_fmt(ua)}, u′(${_fmt(a)})=${_fmt(up)}, v(${_fmt(a)})=${_fmt(va)}, v′(${_fmt(a)})=${_fmt(vp)}이므로 F′(${_fmt(a)})=${_fmt(value)}이다.',
      );
    }
    if (mode == 2) {
      return _numberMc(
        typeId: 'd07_product_basic',
        stem:
            '같은 점 x=${_fmt(a)}에서 f=${_fmt(ua)}, f′=${_fmt(up)}, g=${_fmt(va)}, g′=${_fmt(vp)}이다. F=fg일 때 F′(${_fmt(a)})의 값은?',
        correct: value,
        explanation:
            '같은 행의 네 값을 써서 F′=f′g+fg′=${_fmt(up)}·${_fmt(va)}+${_fmt(ua)}·${_fmt(vp)}=${_fmt(value)}이다.',
      );
    }
    return _mc(
      typeId: 'd07_product_basic',
      stem: 'F(x)=($u)($v)를 미분하는 방법으로 옳은 것은?',
      options: const [
        '한 인자씩 미분한 두 기여를 더하고, 각 항에는 미분하지 않은 다른 인자를 남긴다.',
        '두 인자를 모두 미분한 뒤 도함수끼리 곱한다.',
        '앞 인자만 미분하고 뒤 인자는 버린다.',
        '두 인자를 더한 뒤 합의 도함수를 구한다.',
        '곱으로 주어진 식은 반드시 전개해야만 미분할 수 있다.',
      ],
      explanation: '곱의 미분법은 (fg)′=f′g+fg′이다. 두 인자의 원래 값이 한 항씩 남는다.',
    );
  }

  static MathProblem _productErrorCorrection(Random random) {
    final mode = random.nextInt(4);
    final p = _nonZero(random, -4, 4);
    final q = -4 + random.nextInt(9);
    final r = _nonZero(random, -3, 3);
    final s = -4 + random.nextInt(9);
    final u = _linear(p, q);
    final v = _quadratic(r, s, 0);
    final up = _fmt(p);
    final vp = _integerPolynomial({1: 2 * r, 0: s});
    final correct = '$up($v)+($u)($vp)';
    final wrong = switch (mode) {
      0 => '$up($vp)',
      1 => '$up($v)',
      2 => '($u)($vp)',
      _ => '$up+($vp)',
    };
    if (mode == 3) {
      return _mc(
        typeId: 'd07_fix_error',
        stem: 'F(x)=($u)($v)를 미분하여 F′(x)=$wrong으로 썼다. 오류를 바르게 설명한 것은?',
        options: const [
          '곱을 합처럼 처리하여 미분하지 않은 다른 인자를 각 항에 남기지 않았다.',
          '두 인자를 모두 원래 식 그대로 남겼다.',
          '상수항의 도함수를 1로 계산했다.',
          '도함수의 두 항을 곱하지 않은 것이 오류이다.',
          '곱의 미분에서는 항상 한 항만 있어야 한다.',
        ],
        explanation: '곱의 변화율에는 두 기여가 있으므로 f′g+fg′의 두 항을 써야 한다.',
      );
    }
    final error = switch (mode) {
      0 => '두 도함수만 곱해 원함수 인자와 두 기여의 합을 빠뜨렸다.',
      1 => '앞 인자가 변하는 기여만 쓰고 뒤 인자가 변하는 항을 빠뜨렸다.',
      _ => '뒤 인자가 변하는 기여만 쓰고 앞 인자가 변하는 항을 빠뜨렸다.',
    };
    return _mc(
      typeId: 'd07_fix_error',
      stem: 'F(x)=($u)($v)에서 F′(x)=$wrong이라고 쓴 풀이를 올바르게 고친 것은?',
      options: _uniqueOptions(correct, [
        wrong,
        '$up($vp)',
        '$up($v)',
        '($u)($vp)',
        '$up+($vp)',
      ]),
      explanation: '$error 올바른 식은 F′(x)=$correct이다.',
    );
  }

  static MathProblem _productValueVsRate(Random random) {
    final mode = random.nextInt(4);
    final a = -3 + random.nextInt(7);
    final fp = _nonZero(random, -5, 5);
    final g = _nonZero(random, -5, 5);
    final gp = _nonZero(random, -5, 5);
    if (mode == 0) {
      return _numberMc(
        typeId: 'd07_value_vs_rate',
        stem:
            'f,g는 x=${_fmt(a)}에서 미분가능하고 f(${_fmt(a)})=0, f′(${_fmt(a)})=${_fmt(fp)}, g(${_fmt(a)})=${_fmt(g)}이다. g′(${_fmt(a)})의 수치가 없어도 (fg)′(${_fmt(a)})의 값은?',
        correct: fp * g,
        explanation:
            '(fg)′=${_fmt(fp)}·${_fmt(g)}+0·g′이므로 g′의 수치와 관계없이 ${_fmt(fp * g)}이다.',
      );
    }
    if (mode == 1) {
      return _mc(
        typeId: 'd07_value_vs_rate',
        stem:
            'f(${_fmt(a)})=0, f′(${_fmt(a)})=${_fmt(fp)}, g(${_fmt(a)})=${_fmt(g)}일 때 (fg)′(${_fmt(a)})를 정하는 데 g′(${_fmt(a)})의 수치가 추가로 필요한가?',
        options: const [
          '필요하지 않다. g′이 곱해지는 f(a)가 0이기 때문이다.',
          '필요하다. 곱의 미분에서는 네 수가 언제나 모두 필요하다.',
          '필요하지 않다. 두 함수의 미분계수는 항상 같다.',
          '필요하다. 함수값이 0이면 미분계수는 정의되지 않는다.',
          '필요하지 않다. 곱의 미분계수는 언제나 0이다.',
        ],
        explanation: 'f(a)g′(a) 항이 0이므로 남은 f′(a)g(a)만 계산하면 된다.',
      );
    }
    if (mode == 2) {
      final f = _nonZero(random, -4, 4);
      final value = fp * g + f * gp;
      return _numberMc(
        typeId: 'd07_value_vs_rate',
        stem:
            '같은 점 x=${_fmt(a)}에서 f=${_fmt(f)}, f′=${_fmt(fp)}, g=${_fmt(g)}, g′=${_fmt(gp)}이다. (fg)′의 값은?',
        correct: value,
        explanation:
            '함숫값과 변화율을 구별하여 f′g+fg′=${_fmt(fp)}·${_fmt(g)}+${_fmt(f)}·${_fmt(gp)}=${_fmt(value)}이다.',
      );
    }
    return _mc(
      typeId: 'd07_value_vs_rate',
      stem:
          'f(${_fmt(a)})=0이라는 이유만으로 (fg)′(${_fmt(a)})=0이라고 결론 낸 풀이를 바르게 고친 것은?',
      options: const [
        'f(a)g′(a)만 0이고 f′(a)g(a)는 남을 수 있으므로 추가 자료를 확인한다.',
        '함숫값이 0이면 미분계수도 반드시 0이므로 결론이 맞다.',
        '곱의 함수값과 곱의 미분계수는 언제나 같다.',
        'f′(a)와 g′(a)를 곱한 값만 확인한다.',
        'g(a)의 값은 곱의 미분과 관계없다.',
      ],
      explanation: '한 함수값이 0이면 두 항 중 하나만 사라진다. 남은 항을 확인해야 한다.',
    );
  }

  static MathProblem _productConstantCondition(Random random) {
    final mode = random.nextInt(4);
    final a = _nonZero(random, -4, 4);
    final b = _nonZero(random, -5, 5);
    final c = 1 + random.nextInt(5);
    final m = _nonZero(random, -3, 3);
    final k = a * (3 * m * m + c) + 2 * b * m;
    if (mode == 0) {
      return _numberMc(
        typeId: 'd07_const_cond',
        stem:
            'F(x)=(ax${_signedTerm(b, 0)})(x²+$c)이고 F′(${_fmt(m)})=${_fmt(k)}이다. 실수 상수 a의 값은?',
        correct: a,
        explanation:
            'F′(x)=a(x²+$c)+(ax${_signedTerm(b, 0)})2x이다. x=${_fmt(m)}를 넣어 일차방정식을 풀면 a=${_fmt(a)}이다.',
      );
    }
    if (mode == 1) {
      return _numberMc(
        typeId: 'd07_const_cond',
        stem:
            'F(x)=(${_fmt(a)}x${_signedTerm(b, 0)})(x²+$c)일 때 F′(${_fmt(m)})의 값은?',
        correct: k,
        explanation:
            '곱의 미분법으로 F′(${_fmt(m)})=${_fmt(a)}(${m * m + c})+(${_fmt(a * m + b)})(${_fmt(2 * m)})=${_fmt(k)}이다.',
      );
    }
    if (mode == 2) {
      final expression =
          '${_fmt(a)}(x²+$c)+(${_fmt(a)}x${_signedTerm(b, 0)})2x';
      return _mc(
        typeId: 'd07_const_cond',
        stem:
            'F(x)=(${_fmt(a)}x${_signedTerm(b, 0)})(x²+$c)이다. F′(x)를 곱의 미분법으로 나타낸 것은?',
        options: _uniqueOptions(expression, [
          '${_fmt(a)}(2x)',
          '(${_fmt(a)})(x²+$c)',
          '(${_fmt(a)}x${_signedTerm(b, 0)})2x',
          '${_fmt(a)}+2x',
          '${_fmt(a)}(x²+$c)+2x',
        ]),
        explanation: '앞 인자를 미분한 항과 뒤 인자를 미분한 항을 모두 더해야 한다.',
      );
    }
    return _mc(
      typeId: 'd07_const_cond',
      stem:
          'F(x)=(ax${_signedTerm(b, 0)})(x²+$c)에서 F′(${_fmt(m)})=${_fmt(k)}일 때 a가 하나로 정해지는 이유는?',
      options: const [
        '곱의 미분법을 적용하면 a에 대한 일차방정식 하나가 되고 그 계수가 0이 아니기 때문이다.',
        '곱으로 된 함수에서는 모든 상수가 자동으로 1이 되기 때문이다.',
        '미분하면 상수 a가 사라지기 때문이다.',
        '함숫값 조건이 없어도 모든 계수는 항상 0이기 때문이다.',
        '두 인자의 도함수를 곱하면 a²만 남기 때문이다.',
      ],
      explanation: '주어진 수를 대입한 식은 a에 대한 일차방정식이며, 이 생성 조건에서는 계수가 0이 아니다.',
    );
  }

  static MathProblem _productSquareForm(Random random) {
    final mode = random.nextInt(4);
    final p = _nonZero(random, -4, 4);
    final q = -5 + random.nextInt(11);
    final u = _quadratic(1, p, q);
    final up = _linear(2, p);
    final factored = '2($u)($up)';
    if (mode == 0) {
      return _mc(
        typeId: 'd07_square_form',
        stem: 'F(x)=($u)²을 같은 인자 두 개의 곱으로 미분한 F′(x)는?',
        options: _uniqueOptions(factored, [
          '($up)²',
          '2($up)',
          '($u)($up)',
          '2($u)²',
          '$u+$up',
        ]),
        explanation: 'F=u·u이므로 F′=u′u+uu′=2uu′=$factored이다.',
      );
    }
    final a = -3 + random.nextInt(7);
    final ua = a * a + p * a + q;
    final upa = 2 * a + p;
    final value = 2 * ua * upa;
    if (mode == 1) {
      return _numberMc(
        typeId: 'd07_square_form',
        stem: 'F(x)=($u)²일 때 F′(${_fmt(a)})의 값은?',
        correct: value,
        explanation:
            '같은 인자 두 개의 곱으로 보면 F′(${_fmt(a)})=2·${_fmt(ua)}·${_fmt(upa)}=${_fmt(value)}이다.',
      );
    }
    if (mode == 2) {
      return _mc(
        typeId: 'd07_square_form',
        stem: 'F(x)=($u)²의 미분을 설명한 것으로 옳은 것은?',
        options: const [
          'u·u로 보고 두 기여 u′u와 uu′를 더하면 2uu′가 된다.',
          '같은 인자이므로 두 도함수를 곱한 (u′)²이 된다.',
          '제곱을 없애고 u′만 남긴다.',
          'u의 함수값을 제곱한 뒤 x와 관계없이 상수로 본다.',
          '일반 합성함수의 미분 공식을 써야만 계산할 수 있다.',
        ],
        explanation: '이 단원에서는 같은 인자를 두 번 곱한 식으로 보고 곱의 미분법을 반복한다.',
      );
    }
    return _mc(
      typeId: 'd07_square_form',
      stem: 'F(x)=($u)²에서 F′(x)=($up)²이라고 쓴 풀이를 바르게 고친 것은?',
      options: _uniqueOptions(factored, [
        '($up)²',
        '2($up)',
        '($u)²($up)',
        '($u)($up)',
        '2($u)²',
      ]),
      explanation: '도함수끼리 곱하지 않고 u′u+uu′의 두 같은 항을 더해야 한다.',
    );
  }

  static MathProblem _productWithoutExpansion(Random random) {
    final mode = random.nextInt(4);
    final a = -2 + random.nextInt(5);
    final p = _nonZero(random, -3, 3);
    final q = -4 + random.nextInt(9);
    final r = -4 + random.nextInt(9);
    final s = _nonZero(random, -2, 2);
    final t = -3 + random.nextInt(7);
    final w = -4 + random.nextInt(9);
    final z = -4 + random.nextInt(9);
    final u = _quadratic(p, q, r);
    final v = _integerPolynomial({3: s, 2: t, 1: w, 0: z});
    final up = _linear(2 * p, q);
    final vp = _integerPolynomial({2: 3 * s, 1: 2 * t, 0: w});
    final ua = p * a * a + q * a + r;
    final va = s * a * a * a + t * a * a + w * a + z;
    final upa = 2 * p * a + q;
    final vpa = 3 * s * a * a + 2 * t * a + w;
    final value = upa * va + ua * vpa;
    if (mode == 0) {
      return _numberMc(
        typeId: 'd07_expand_hard',
        stem: 'f(x)=($u)($v)일 때 전개하지 않고 구한 f′(${_fmt(a)})의 값은?',
        correct: value,
        explanation:
            'u, u′, v, v′의 x=${_fmt(a)}에서의 값은 ${_fmt(ua)}, ${_fmt(upa)}, ${_fmt(va)}, ${_fmt(vpa)}이다. 따라서 f′=${_fmt(value)}이다.',
      );
    }
    final expression = '($up)($v)+($u)($vp)';
    if (mode == 1) {
      return _mc(
        typeId: 'd07_expand_hard',
        stem: 'f(x)=($u)($v)의 도함수를 전개하지 않은 형태로 옳게 나타낸 것은?',
        options: _uniqueOptions(expression, [
          '($up)($vp)',
          '($up)($v)',
          '($u)($vp)',
          '($up)+($vp)',
          '($u)+($v)',
        ]),
        explanation: '두 인자를 u, v로 두면 f′=u′v+uv′=$expression이다.',
      );
    }
    if (mode == 2) {
      return _mc(
        typeId: 'd07_expand_hard',
        stem: 'f(x)=($u)($v)에서 f′(${_fmt(a)})만 필요할 때 가장 효율적인 방법은?',
        options: const [
          'u(a), u′(a), v(a), v′(a)만 구해 u′(a)v(a)+u(a)v′(a)에 넣는다.',
          '오차식으로 모두 전개한 뒤 모든 계수를 외운다.',
          '두 도함수의 값만 곱한다.',
          '두 함수값만 더한다.',
          '한 인자의 값이 0인지와 관계없이 두 항을 모두 버린다.',
        ],
        explanation: '한 점의 미분계수는 네 값만 계산하면 되므로 복잡한 전개와 정리를 피할 수 있다.',
      );
    }
    return _mc(
      typeId: 'd07_expand_hard',
      stem: 'f(x)=($u)($v)에서 f′(${_fmt(a)})=$upa·$vpa라고 쓴 풀이를 바르게 고친 것은?',
      options: _uniqueOptions(
        'f′(${_fmt(a)})=$upa·${_fmt(va)}+${_fmt(ua)}·$vpa=${_fmt(value)}',
        [
          'f′(${_fmt(a)})=$upa·$vpa',
          'f′(${_fmt(a)})=${_fmt(ua)}·${_fmt(va)}',
          'f′(${_fmt(a)})=$upa+${_fmt(vpa)}',
          'f′(${_fmt(a)})=${_fmt(ua)}+${_fmt(va)}',
          'f′(${_fmt(a)})=0',
          'f′(${_fmt(a)})=${_fmt(value + 1)}',
          'f′(${_fmt(a)})=${_fmt(value - 1)}',
          'f′(${_fmt(a)})=${_fmt(-value)}',
          'f′(${_fmt(a)})=${_fmt(value + 2)}',
        ],
      ),
      explanation: '도함수끼리 곱하지 않고 다른 인자의 원래 값을 한 번씩 곱한 두 항을 더한다.',
    );
  }

  static MathProblem _limitAndProduct(Random random) {
    final mode = random.nextInt(4);
    final a = _nonZero(random, -3, 3);
    final c = _nonZero(random, -6, 6);
    final useSquareDenominator = random.nextBool();
    final limit = _nonZero(random, -4, 4);
    final fp = useSquareDenominator ? 2 * a * limit : limit;
    final hKind = random.nextInt(3);
    final h = switch (hKind) {
      0 => 'x',
      1 => 'x²+1',
      _ => 'x³',
    };
    final ha = switch (hKind) {
      0 => a,
      1 => a * a + 1,
      _ => a * a * a,
    };
    final hp = switch (hKind) {
      0 => 1,
      1 => 2 * a,
      _ => 3 * a * a,
    };
    final answer = hp * c + ha * fp;
    final denominator = useSquareDenominator
        ? 'x²−${a * a}'
        : 'x${_signedTerm(-a, 0)}';
    final condition =
        'lim_{x→${_fmt(a)}}(f(x)${_signedTerm(-c, 0)})/($denominator)=${_fmt(limit)}';
    if (mode == 0) {
      return _numberMc(
        typeId: 'd07_limit_product',
        stem: '다항함수 f가 $condition을 만족한다. g(x)=($h)f(x)일 때 g′(${_fmt(a)})의 값은?',
        correct: answer,
        explanation:
            '먼저 f(${_fmt(a)})=${_fmt(c)}, f′(${_fmt(a)})=${_fmt(fp)}를 얻는다. g′=h′f+hf′에 넣으면 ${_fmt(answer)}이다.',
      );
    }
    if (mode == 1) {
      return _mc(
        typeId: 'd07_limit_product',
        stem:
            '다항함수 f가 $condition을 만족할 때 (f(${_fmt(a)}), f′(${_fmt(a)}))로 옳은 것은?',
        options: _uniqueOptions('(${_fmt(c)}, ${_fmt(fp)})', [
          '(${_fmt(fp)}, ${_fmt(c)})',
          '(0, ${_fmt(limit)})',
          '(${_fmt(c)}, ${_fmt(limit)})',
          '(${_fmt(-c)}, ${_fmt(fp)})',
          '(${_fmt(c)}, ${_fmt(-fp)})',
          '(${_fmt(c + 1)}, ${_fmt(fp)})',
          '(${_fmt(c)}, ${_fmt(fp + 1)})',
          '(${_fmt(c - 1)}, ${_fmt(fp)})',
          '(${_fmt(c)}, ${_fmt(fp - 1)})',
        ]),
        explanation:
            '극한이 유한하므로 분자는 0으로 가서 f(${_fmt(a)})=${_fmt(c)}이다. 분모의 남는 인수를 보정하면 f′(${_fmt(a)})=${_fmt(fp)}이다.',
      );
    }
    if (mode == 2) {
      return _mc(
        typeId: 'd07_limit_product',
        stem: '다항함수 f가 $condition을 만족하고 g(x)=($h)f(x)이다. g′를 구하는 순서로 옳은 것은?',
        options: const [
          '극한에서 f(a), f′(a)를 구한 뒤 h′(a)f(a)+h(a)f′(a)에 넣는다.',
          '극한값을 바로 g′(a)로 사용한다.',
          'f(a)와 f′(a)를 곱한 뒤 h(a)를 더한다.',
          'h′(a)와 f′(a)만 곱한다.',
          '분모가 0으로 가므로 극한 조건을 버린다.',
        ],
        explanation: '극한 조건과 곱의 미분법을 순서대로 연결해야 한다.',
      );
    }
    return _mc(
      typeId: 'd07_limit_product',
      stem:
          '다항함수 f가 $condition을 만족한다. “극한값이 곧 f′(${_fmt(a)})이다.”라는 판단을 바르게 고친 것은?',
      options: useSquareDenominator
          ? const [
              '분모를 (x−a)(x+a)로 나누어 남는 x+a의 극한값까지 보정한다.',
              '분모가 제곱식이면 미분계수는 항상 0이다.',
              '극한값에 f(a)를 곱하면 미분계수이다.',
              'x+a를 0으로 두어 미분계수를 구한다.',
              '다항함수에서는 극한 조건으로 미분계수를 구할 수 없다.',
            ]
          : const [
              '분모가 x−a이므로 f(a)를 확인한 뒤 주어진 극한을 f′(a)로 읽는다.',
              '분모가 x−a이면 미분계수는 항상 0이다.',
              '극한값에 f(a)를 곱해야 미분계수이다.',
              '분모에 x=a를 바로 대입해 0으로 정한다.',
              '다항함수에서는 극한 조건으로 미분계수를 구할 수 없다.',
            ],
      explanation: useSquareDenominator
          ? 'x²−a²=(x−a)(x+a)이므로 f′(a)/(2a)가 주어진 극한이 된다.'
          : 'f(a)를 확인하면 주어진 식이 미분계수의 정의와 같다.',
    );
  }

  static MathProblem _chainValue(Random random) {
    final mode = random.nextInt(4);
    final a = _nonZero(random, -4, 4);
    final b = -5 + random.nextInt(11);
    final k = _nonZero(random, -3, 3);
    final c = -5 + random.nextInt(11);
    final p = -3 + random.nextInt(7);
    final inner = _linear(a, b);
    final u = a * p + b;
    final value = k * u * u + c;
    final slope = 2 * k * u * a;
    if (mode == 0) {
      final correct = '(${_fmt(value)}, ${_fmt(slope)})';
      return _mc(
        typeId: 'd08_chain_value',
        stem:
            'f(u)=${_integerPolynomial({2: k, 0: c}).replaceAll('x', 'u')}, g(x)=$inner이고 F(x)=f(g(x))이다. F(${_fmt(p)})와 F′(${_fmt(p)})를 순서대로 바르게 나열한 것은?',
        options: _uniqueOptions(correct, [
          '(${_fmt(slope)}, ${_fmt(value)})',
          '(${_fmt(u)}, ${_fmt(2 * k * u)})',
          '(${_fmt(value)}, ${_fmt(2 * k * u)})',
          '(${_fmt(u)}, ${_fmt(slope)})',
          '(${_fmt(value + 1)}, ${_fmt(slope)})',
          '(0, 0)',
          '주어진 정보만으로 정할 수 없다.',
          'F의 함숫값만 정할 수 있다.',
          'F의 미분계수만 정할 수 있다.',
          'F의 함숫값과 미분계수가 모두 존재하지 않는다.',
          '두 값은 항상 서로 같다.',
        ]),
        explanation:
            'g(${_fmt(p)})=${_fmt(u)}이므로 F(${_fmt(p)})=${_fmt(value)}이다. f′(${_fmt(u)})=${_fmt(2 * k * u)}, g′(${_fmt(p)})=${_fmt(a)}이므로 F′(${_fmt(p)})=${_fmt(slope)}이다.',
      );
    }
    if (mode == 1) {
      return _numberMc(
        typeId: 'd08_chain_value',
        stem:
            'f(u)=${_integerPolynomial({2: k, 0: c}).replaceAll('x', 'u')}, g(x)=$inner이고 F=f∘g일 때 F′(${_fmt(p)})의 값은?',
        correct: slope,
        explanation:
            '바깥 미분계수는 처음 입력 ${_fmt(p)}가 아니라 중간 입력 g(${_fmt(p)})=${_fmt(u)}에서 구한다. 따라서 F′(${_fmt(p)})=f′(${_fmt(u)})g′(${_fmt(p)})=${_fmt(slope)}이다.',
      );
    }
    if (mode == 2) {
      final outerSlope = 2 * k * u;
      return _mc(
        typeId: 'd08_chain_value',
        stem:
            'f(u)=${_integerPolynomial({2: k, 0: c}).replaceAll('x', 'u')}, g(x)=$inner이다. x=${_fmt(p)}에서 F(x)=f(g(x))의 미분계수를 구할 때 필요한 두 변화율을 순서대로 고른 것은?',
        options: _uniqueOptions(
          'f′(g(${_fmt(p)}))=${_fmt(outerSlope)}, g′(${_fmt(p)})=${_fmt(a)}',
          [
            'f′(${_fmt(p)})=${_fmt(2 * k * p)}, g′(${_fmt(p)})=${_fmt(a)}',
            'f′(g(${_fmt(p)}))=${_fmt(outerSlope)}, g(${_fmt(p)})=${_fmt(u)}',
            'f(g(${_fmt(p)}))=${_fmt(value)}, g′(${_fmt(p)})=${_fmt(a)}',
            'f′(${_fmt(p)})=${_fmt(2 * k * p)}, g(${_fmt(p)})=${_fmt(u)}',
            'f′(g(${_fmt(p)}))=${_fmt(outerSlope + 1)}, g′(${_fmt(p)})=${_fmt(a)}',
          ],
        ),
        explanation:
            '바깥 함수 f는 g(${_fmt(p)})=${_fmt(u)}를 입력으로 받는다. 그래서 f′(g(${_fmt(p)}))와 처음 입력에서의 g′(${_fmt(p)})를 곱한다.',
      );
    }
    return _mc(
      typeId: 'd08_chain_value',
      stem:
          'f(u)=${_integerPolynomial({2: k, 0: c}).replaceAll('x', 'u')}, g(x)=$inner, F(x)=f(g(x))이다. F′(${_fmt(p)})를 구하는 식으로 옳은 것은?',
      options: _uniqueOptions('f′(g(${_fmt(p)}))g′(${_fmt(p)})', [
        'f′(${_fmt(p)})g′(${_fmt(p)})',
        'f(g(${_fmt(p)}))g′(${_fmt(p)})',
        'f′(g(${_fmt(p)}))g(${_fmt(p)})',
        'f′(${_fmt(p)})+g′(${_fmt(p)})',
        'f′(g(${_fmt(p)}))+g′(${_fmt(p)})',
      ]),
      explanation:
          '합성의 미분계수는 바깥 미분계수를 중간 입력에서 구한 f′(g(a))와 안쪽 미분계수 g′(a)의 곱이다.',
    );
  }

  static MathProblem _chainPowerForm(Random random) {
    final mode = random.nextInt(4);
    final a = _nonZero(random, -3, 3);
    final b = _nonZero(random, -3, 3);
    final n = 2 + random.nextInt(3);
    final p = -2 + random.nextInt(5);
    final inner = _linear(a, b);
    final u = a * p + b;
    final value = n * _intPow(u, n - 1) * a;
    final correct = '${_fmt(n * a)}($inner)${_superscript(n - 1)}';
    if (mode == 0) {
      return _mc(
        typeId: 'd08_power_form',
        stem: 'F(x)=($inner)${_superscript(n)}의 도함수는?',
        options: _uniqueOptions(correct, [
          '${_fmt(n)}($inner)${_superscript(n - 1)}',
          '${_fmt(a)}($inner)${_superscript(n - 1)}',
          '${_fmt(n * a)}($inner)${_superscript(n)}',
          '${_fmt(_intPow(a, n))}($inner)${_superscript(n - 1)}',
          '${_fmt(n * a)}(${_fmt(a)})${_superscript(n - 1)}',
          '0',
          '1',
        ]),
        explanation:
            '바깥 거듭제곱을 미분한 n($inner)${_superscript(n - 1)}에 안쪽 식의 미분계수 ${_fmt(a)}를 곱하면 $correct이다.',
      );
    }
    if (mode == 1) {
      return _numberMc(
        typeId: 'd08_power_form',
        stem: 'F(x)=($inner)${_superscript(n)}일 때 F′(${_fmt(p)})의 값은?',
        correct: value,
        explanation:
            'F′(x)=$correct이고, 안쪽 값은 ${_fmt(u)}이므로 F′(${_fmt(p)})=${_fmt(value)}이다.',
      );
    }
    if (mode == 2) {
      return _mc(
        typeId: 'd08_power_form',
        stem: 'F(x)=($inner)${_superscript(n)}을 미분하는 과정에 대한 설명으로 옳은 것은?',
        options: const [
          '바깥 거듭제곱을 미분한 뒤 안쪽 다항식의 미분계수를 곱한다.',
          '안쪽 다항식만 미분하고 바깥 지수는 그대로 둔다.',
          '바깥 지수만 계수로 내리고 안쪽 미분계수는 생략한다.',
          '안쪽 다항식의 도함수를 바깥 지수만큼 거듭제곱한다.',
          '괄호를 포함한 식은 전개하기 전에는 미분할 수 없다.',
        ],
        explanation:
            '($inner)${_superscript(n)}은 바깥 함수 u${_superscript(n)}과 안쪽 함수 $inner의 합성이다. 두 변화율을 곱해야 한다.',
      );
    }
    return _mc(
      typeId: 'd08_power_form',
      stem:
          'F(x)=($inner)${_superscript(n)}이다. F′(x)를 구할 때 안쪽 미분을 빠뜨린 식을 바르게 고친 것은?',
      options: _uniqueOptions(correct, [
        '${_fmt(n)}($inner)${_superscript(n - 1)}',
        '${_fmt(n)}(${_fmt(a)})${_superscript(n - 1)}',
        '${_fmt(n * a)}($inner)${_superscript(n)}',
        '${_fmt(a)}($inner)${_superscript(n)}',
        '${_fmt(n + a)}($inner)${_superscript(n - 1)}',
        '0',
        '1',
      ]),
      explanation: '안쪽 식의 미분계수 ${_fmt(a)}까지 곱해야 하므로 $correct이다.',
    );
  }

  static MathProblem _chainTable(Random random) {
    final mode = random.nextInt(4);
    final a = -3 + random.nextInt(7);
    var u = -3 + random.nextInt(7);
    if (u == a) u += 2;
    final fpAtA = _nonZero(random, -5, 5);
    final fpAtU = _nonZero(random, -5, 5);
    final gpAtA = _nonZero(random, -4, 4);
    final fAtU = -6 + random.nextInt(13);
    final value = fpAtU * gpAtA;
    final data =
        'x=${_fmt(a)}에서 f′=${_fmt(fpAtA)}, g=${_fmt(u)}, g′=${_fmt(gpAtA)}이고, x=${_fmt(u)}에서 f=${_fmt(fAtU)}, f′=${_fmt(fpAtU)}이다.';
    if (mode == 0) {
      return _numberMc(
        typeId: 'd08_table_chain',
        stem: '다항함수 f,g의 표에서 $data F=f∘g일 때 F′(${_fmt(a)})의 값은?',
        correct: value,
        explanation:
            'g(${_fmt(a)})=${_fmt(u)}이므로 f′는 입력 ${_fmt(u)}인 행에서 고른다. 따라서 F′(${_fmt(a)})=${_fmt(fpAtU)}·${_fmt(gpAtA)}=${_fmt(value)}이다.',
      );
    }
    if (mode == 1) {
      final correct =
          'f′(${_fmt(u)})=${_fmt(fpAtU)}, g′(${_fmt(a)})=${_fmt(gpAtA)}';
      return _mc(
        typeId: 'd08_table_chain',
        stem: '다항함수 f,g의 표에서 $data F′(${_fmt(a)})를 구할 때 골라야 하는 두 자료는?',
        options: _uniqueOptions(correct, [
          'f′(${_fmt(a)})=${_fmt(fpAtA)}, g′(${_fmt(a)})=${_fmt(gpAtA)}',
          'f(${_fmt(u)})=${_fmt(fAtU)}, g′(${_fmt(a)})=${_fmt(gpAtA)}',
          'f′(${_fmt(u)})=${_fmt(fpAtU)}, g(${_fmt(a)})=${_fmt(u)}',
          'f′(${_fmt(a)})=${_fmt(fpAtA)}, g(${_fmt(a)})=${_fmt(u)}',
          'f′(${_fmt(u)})=${_fmt(fpAtU)}, g′(${_fmt(u)})=${_fmt(fpAtU)}',
        ]),
        explanation: '바깥 f′는 중간 입력 g(a)의 행에서, 안쪽 g′는 처음 입력 a의 행에서 고른다.',
      );
    }
    if (mode == 2) {
      return _mc(
        typeId: 'd08_table_chain',
        stem:
            '다항함수 f,g의 표에서 $data 학생이 F′(${_fmt(a)})=f′(${_fmt(a)})g′(${_fmt(a)})로 계산했다. 오류를 바르게 설명한 것은?',
        options: const [
          '바깥 함수의 미분계수를 처음 입력이 아니라 중간 입력 g(a)에서 찾아야 한다.',
          '안쪽 함수의 미분계수를 중간 입력 g(a)에서 찾아야 한다.',
          '두 미분계수를 더해야 하는데 곱한 것이 오류이다.',
          '미분계수 대신 두 함숫값을 곱해야 한다.',
          '표로 주어진 함수는 합성의 미분법을 적용할 수 없다.',
        ],
        explanation: 'F′(a)=f′(g(a))g′(a)이다. f′의 행은 g(a)=${_fmt(u)}인 행이어야 한다.',
      );
    }
    return _mc(
      typeId: 'd08_table_chain',
      stem: '다항함수 f,g의 표에서 $data F′(${_fmt(a)})가 0이 되는 충분조건을 고른 것은?',
      options: const [
        'f′(g(a))=0 또는 g′(a)=0이다.',
        'f(a)=0 또는 g(a)=0이다.',
        'f′(a)=0 또는 g(a)=0이다.',
        'f(g(a))=0이면 다른 조건 없이 항상 성립한다.',
        'f(a)와 g(a)의 부호가 서로 다르면 성립한다.',
      ],
      explanation: 'F′(a)=f′(g(a))g′(a)이므로 두 인자 중 하나가 0이면 곱도 0이다.',
    );
  }

  static MathProblem _chainErrorCorrection(Random random) {
    final mode = random.nextInt(4);
    final a = _nonZero(random, -4, 4);
    final b = _nonZero(random, -4, 4);
    final n = 2 + random.nextInt(4);
    final inner = _linear(a, b);
    final correct = '${_fmt(n * a)}($inner)${_superscript(n - 1)}';
    final wrong = switch (mode) {
      0 => '${_fmt(n)}($inner)${_superscript(n - 1)}',
      1 => '${_fmt(_intPow(a, n))}($inner)${_superscript(n - 1)}',
      2 => '${_fmt(n * a)}($inner)${_superscript(n)}',
      _ => '${_fmt(a)}($inner)${_superscript(n - 1)}',
    };
    final reason = switch (mode) {
      0 => '안쪽 다항식의 미분계수 ${_fmt(a)}를 곱하지 않았다.',
      1 => '안쪽 미분계수를 곱하는 대신 거듭제곱했다.',
      2 => '바깥 지수를 하나 줄이지 않았다.',
      _ => '바깥 지수 $n을 계수로 곱하지 않았다.',
    };
    if (mode == 0 || mode == 2) {
      return _mc(
        typeId: 'd08_fix_error',
        stem:
            'F(x)=($inner)${_superscript(n)}을 미분하여 F′(x)=$wrong으로 썼다. 옳은 교정은?',
        options: _uniqueOptions('$reason 따라서 F′(x)=$correct이다.', [
          '안쪽 식을 먼저 전개하지 않은 것이 오류이다.',
          '두 함수의 도함수를 더하지 않은 것이 오류이다.',
          '괄호 안의 상수항을 1로 미분해야 한다.',
          '오류가 없으므로 원래 식이 옳다.',
          '바깥 함수의 원래 값을 한 번 더 곱해야 한다.',
        ]),
        explanation: '$reason 합성의 두 변화율을 모두 반영하면 $correct이다.',
      );
    }
    if (mode == 1) {
      return _mc(
        typeId: 'd08_fix_error',
        stem: 'F(x)=($inner)${_superscript(n)}의 도함수를 $wrong으로 계산했다. 바르게 고친 식은?',
        options: _uniqueOptions(correct, [
          '${_fmt(n)}($inner)${_superscript(n - 1)}',
          '${_fmt(_intPow(a, n))}($inner)${_superscript(n)}',
          '${_fmt(a)}($inner)${_superscript(n)}',
          '${_fmt(n + a)}($inner)${_superscript(n - 1)}',
          '${_fmt(n * a)}(${_fmt(a)})${_superscript(n - 1)}',
          '0',
          '1',
        ]),
        explanation: '$reason 안쪽 미분계수는 한 번 곱하므로 $correct이다.',
      );
    }
    return _mc(
      typeId: 'd08_fix_error',
      stem: 'F(x)=($inner)${_superscript(n)}을 미분할 때 $wrong이라는 결과가 나왔다. 빠뜨린 것은?',
      options: _uniqueOptions('바깥 지수 $n', [
        '안쪽 식의 상수항 $b',
        '안쪽 식 전체 $inner',
        '함숫값 F(0)',
        '안쪽 미분계수 ${_fmt(a)}',
        '바깥 함수의 상수항',
      ]),
      explanation: '$reason 올바른 도함수는 $correct이다.',
    );
  }

  static MathProblem _chainPowerProduct(Random random) {
    final mode = random.nextInt(4);
    final a = _nonZero(random, -2, 2);
    final b = -3 + random.nextInt(7);
    final c = _nonZero(random, -2, 2);
    final d = -3 + random.nextInt(7);
    final m = 2 + random.nextInt(2);
    final n = 2 + random.nextInt(2);
    final p = -1 + random.nextInt(3);
    final u = a * p + b;
    final v = c * p + d;
    final value =
        m * _intPow(u, m - 1) * a * _intPow(v, n) +
        _intPow(u, m) * n * _intPow(v, n - 1) * c;
    final left = '(${_linear(a, b)})${_superscript(m)}';
    final right = '(${_linear(c, d)})${_superscript(n)}';
    if (mode == 0) {
      return _numberMc(
        typeId: 'd08_power_product',
        stem: 'f(x)=$left$right일 때 f′(${_fmt(p)})의 값은?',
        correct: value,
        explanation:
            'u=$left, v=$right로 두고 f′=u′v+uv′를 쓴다. 각 거듭제곱에는 안쪽 미분계수까지 곱하면 f′(${_fmt(p)})=${_fmt(value)}이다.',
      );
    }
    if (mode == 1) {
      final root = -d;
      final rootInner = _linear(1, d);
      final other = _linear(a, b);
      return _mc(
        typeId: 'd08_power_product',
        stem:
            'f(x)=($other)${_superscript(m)}($rootInner)${_superscript(n)}이다. x=${_fmt(root)}에서 f′(x)의 값에 대한 설명으로 옳은 것은?',
        options: const [
          '두 곱셈 항에 모두 (x−a)의 인수가 남아 미분계수는 0이다.',
          '함숫값이 0이면 미분계수는 언제나 존재하지 않는다.',
          '앞 인자의 미분계수만 남으므로 반드시 1이다.',
          '뒤 인자의 지수가 2 이상이어도 미분계수는 항상 0이 아니다.',
          '곱의 두 인자를 각각 미분한 뒤 도함수끼리 곱해야 한다.',
        ],
        explanation:
            '뒤 인자의 지수 n이 2 이상이므로 곱의 미분법으로 만든 두 항에 모두 ($rootInner)의 인수가 남는다. x=${_fmt(root)}에서 두 항이 0이다.',
      );
    }
    if (mode == 2) {
      return _mc(
        typeId: 'd08_power_product',
        stem: 'f(x)=$left$right의 도함수를 구하는 순서로 옳은 것은?',
        options: const [
          '두 거듭제곱을 각각 합성으로 미분한 뒤 곱의 미분법으로 두 기여를 더한다.',
          '두 거듭제곱의 도함수만 서로 곱한다.',
          '각 괄호의 지수만 더한 뒤 하나의 거듭제곱으로 미분한다.',
          '두 괄호 안의 일차식을 더한 뒤 미분한다.',
          '함숫값을 먼저 구하면 어느 점에서도 미분계수는 0이다.',
        ],
        explanation: '안쪽에는 합성의 미분법을, 두 큰 인자의 곱에는 곱의 미분법을 차례로 적용한다.',
      );
    }
    return _mc(
      typeId: 'd08_power_product',
      stem: 'f(x)=$left$right에서 x=${_fmt(p)}의 미분계수를 전개 없이 구할 때 필요한 값의 묶음은?',
      options: const [
        '두 큰 인자의 함숫값과 각각의 미분계수',
        '두 큰 인자의 미분계수만',
        '두 괄호 안 일차식의 함숫값만',
        '원래 함수의 함숫값 하나만',
        '두 지수의 합과 차만',
      ],
      explanation: '곱의 미분계수 u′v+uv′를 계산하려면 같은 점의 u, u′, v, v′가 필요하다.',
    );
  }

  static MathProblem _chainLimitIdentity(Random random) {
    final mode = random.nextInt(4);
    final a = _nonZero(random, -3, 3);
    final b = _nonZero(random, -3, 3);
    final m = _nonZero(random, -4, 4);
    final n = 2 + random.nextInt(2);
    if (mode == 0) {
      final value = n * _intPow(b, n - 1) * m;
      return _numberMc(
        typeId: 'd08_limit_identity',
        stem:
            '다항함수 f가 lim_{x→${_fmt(a)}}(f(x)−${_fmt(b)})/(x−${_fmt(a)})=${_fmt(m)}를 만족한다. g(x)={f(x)}${_superscript(n)}일 때 g′(${_fmt(a)})의 값은?',
        correct: value,
        explanation:
            'f(${_fmt(a)})=${_fmt(b)}, f′(${_fmt(a)})=${_fmt(m)}이다. 따라서 g′(${_fmt(a)})=$n·${_fmt(b)}${_superscript(n - 1)}·${_fmt(m)}=${_fmt(value)}이다.',
      );
    }
    if (mode == 1) {
      final limit = _nonZero(random, -4, 4);
      final fp = 2 * a * limit;
      final value = n * _intPow(b, n - 1) * fp;
      return _numberMc(
        typeId: 'd08_limit_identity',
        stem:
            '다항함수 f가 f(${_fmt(a)})=${_fmt(b)}, lim_{x→${_fmt(a)}}(f(x)−f(${_fmt(a)}))/(x²−${_fmt(a * a)})=${_fmt(limit)}를 만족한다. g(x)={f(x)}${_superscript(n)}일 때 g′(${_fmt(a)})의 값은?',
        correct: value,
        explanation:
            'x²−${_fmt(a * a)}=(x−${_fmt(a)})(x+${_fmt(a)})이므로 f′(${_fmt(a)})=${_fmt(fp)}이다. 합성의 미분법을 적용하면 ${_fmt(value)}이다.',
      );
    }
    if (mode == 2) {
      final k = 2 + random.nextInt(4);
      final c = -3 + random.nextInt(7);
      final p = -2 + random.nextInt(5);
      final alpha = _nonZero(random, -3, 3);
      final beta = _nonZero(random, -4, 4);
      final target = k * p + c;
      final value = 3 * alpha * p * p + beta;
      return _numberMc(
        typeId: 'd08_limit_identity',
        stem:
            '다항함수 f가 모든 실수 x에 대하여 f(${_linear(k, c)})=${_integerPolynomial({3: k * alpha, 1: k * beta})}을 만족한다. f′(${_fmt(target)})의 값은?',
        correct: value,
        explanation:
            '양변을 미분하면 ${_fmt(k)}f′(${_linear(k, c)})=${_integerPolynomial({2: 3 * k * alpha, 0: k * beta})}이다. x=${_fmt(p)}를 넣고 ${_fmt(k)}로 나누면 ${_fmt(value)}이다.',
      );
    }
    return _mc(
      typeId: 'd08_limit_identity',
      stem:
          '다항함수 f와 양의 정수 n에 대해 g(x)={f(x)}${_superscript(n)}이다. 한 점 a의 미분계수를 구하는 설명으로 옳은 것은?',
      options: const [
        'g′(a)=n{f(a)}ⁿ⁻¹f′(a)로 계산한다.',
        'g′(a)={f′(a)}ⁿ으로 계산한다.',
        'g′(a)=n{f(a)}ⁿ⁻¹이고 f′(a)는 생략한다.',
        'f(a)=0이면 n의 값과 관계없이 미분계수가 존재하지 않는다.',
        '극한으로 f′(a)를 구한 경우에는 합성의 미분법을 사용할 수 없다.',
      ],
      explanation: '바깥 거듭제곱의 변화율과 안쪽 f의 변화율을 곱해야 한다.',
    );
  }

  static MathProblem _tangentBasic(Random random) {
    final mode = random.nextInt(4);
    final leading = _nonZero(random, -3, 3);
    final linear = -5 + random.nextInt(11);
    final constant = -6 + random.nextInt(13);
    final a = -3 + random.nextInt(7);
    final slope = 2 * leading * a + linear;
    final value = leading * a * a + linear * a + constant;
    final intercept = value - slope * a;
    final function = _quadratic(leading, linear, constant);
    final tangent = 'y=${_linear(slope, intercept)}';
    if (mode == 0) {
      return _mc(
        typeId: 'd09_tangent_basic',
        stem: '곡선 y=$function 위의 점 중 x좌표가 ${_fmt(a)}인 점에서의 접선의 방정식은?',
        options: _uniqueOptions(tangent, [
          'y=${_linear(slope, value)}',
          'y=${_linear(value, intercept)}',
          'y=${_linear(slope + 1, intercept)}',
          'y=${_linear(slope, intercept + 1)}',
          'y=${_linear(a, value - a * a)}',
          'y=${_linear(-slope, intercept)}',
          'y=${_linear(slope - 1, intercept - 1)}',
          'y=${_linear(value + 1, intercept + 2)}',
          'y=${_linear(a + 2, value + 3)}',
          'y=${_linear(-slope - 1, -intercept + 1)}',
        ]),
        explanation:
            '접점은 (${_fmt(a)},${_fmt(value)})이고 기울기는 f′(${_fmt(a)})=${_fmt(slope)}이다. ${_difference('y', value)}=${_fmt(slope)}(${_difference('x', a)})를 정리하면 $tangent이다.',
      );
    }
    if (mode == 1) {
      return _numberMc(
        typeId: 'd09_tangent_basic',
        stem: '곡선 y=$function의 x=${_fmt(a)}인 점에서 그은 접선의 y절편은?',
        correct: intercept,
        explanation:
            '접선의 기울기는 ${_fmt(slope)}이고 접점은 (${_fmt(a)},${_fmt(value)})이다. 접선 $tangent의 y절편은 ${_fmt(intercept)}이다.',
      );
    }
    if (mode == 2) {
      return _mc(
        typeId: 'd09_tangent_basic',
        stem: '곡선 y=$function의 x=${_fmt(a)}인 점에서의 접선을 구하는 과정으로 옳은 것은?',
        options: _uniqueOptions(
          '접점 (${_fmt(a)},${_fmt(value)})과 기울기 f′(${_fmt(a)})=${_fmt(slope)}를 모두 사용한다.',
          [
            '기울기 ${_fmt(slope)}만 같으면 접점을 지나지 않아도 된다.',
            '접점 (${_fmt(a)},${_fmt(value)})만 지나면 기울기는 달라도 된다.',
            '접점의 y좌표 ${_fmt(value)}를 접선의 기울기로 사용한다.',
            '접점의 x좌표 ${_fmt(a)}를 접선의 y절편으로 사용한다.',
            'f(${_fmt(a)})와 f′(${_fmt(a)})를 더한 값을 기울기로 사용한다.',
          ],
        ),
        explanation:
            '한 점과 기울기가 직선 하나를 정한다. 접선은 접점을 지나고 그 점에서의 기울기가 f′(a)와 같아야 한다.',
      );
    }
    return _mc(
      typeId: 'd09_tangent_basic',
      stem:
          '곡선 y=$function의 x=${_fmt(a)}인 점에서 접선을 구하면서 ${_difference('y', a)}=${_fmt(slope)}(${_difference('x', a)})로 세웠다. 바르게 고친 식은?',
      options: _uniqueOptions(
        '${_difference('y', value)}=${_fmt(slope)}(${_difference('x', a)})',
        [
          '${_difference('y', a)}=${_fmt(value)}(${_difference('x', a)})',
          '${_difference('y', value)}=${_fmt(a)}(${_difference('x', slope)})',
          '${_difference('y', slope)}=${_fmt(value)}(${_difference('x', a)})',
          '${_difference('y', value)}=${_fmt(slope)}(${_difference('x', value)})',
          'y=${_fmt(slope)}(${_difference('x', a)})',
          '${_difference('y', value + 1)}=${_fmt(slope)}(${_difference('x', a)})',
          '${_difference('y', value)}=${_fmt(slope + 1)}(${_difference('x', a)})',
          '${_difference('y', value + 2)}=${_fmt(slope - 1)}(${_difference('x', a + 1)})',
          '${_difference('y', value - 2)}=${_fmt(slope + 2)}(${_difference('x', a - 1)})',
          '${_difference('y', -value - 1)}=${_fmt(-slope + 1)}(${_difference('x', -a - 1)})',
          '${_difference('y', value + 3)}=${_fmt(slope + 3)}(${_difference('x', a + 2)})',
          '${_difference('y', value - 3)}=${_fmt(slope - 3)}(${_difference('x', a - 2)})',
        ],
      ),
      explanation: '점-기울기식에는 접점 (a,f(a))의 두 좌표가 들어가므로 y−f(a)=f′(a)(x−a)이다.',
    );
  }

  static MathProblem _tangentGivenSlope(Random random) {
    final mode = random.nextInt(4);
    final t = 1 + random.nextInt(4);
    final q = -5 + random.nextInt(11);
    final c = -5 + random.nextInt(11);
    final slope = 3 * t * t + q;
    final b1 = c - 2 * t * t * t;
    final b2 = c + 2 * t * t * t;
    final function = _integerPolynomial({3: 1, 1: q, 0: c});
    final pair = 'y=${_linear(slope, b1)}, y=${_linear(slope, b2)}';
    if (mode == 0) {
      return _mc(
        typeId: 'd09_given_slope',
        stem: '곡선 y=$function에 접하고 기울기가 ${_fmt(slope)}인 모든 직선은?',
        options: _uniqueOptions(pair, [
          'y=${_linear(slope, b1)}만',
          'y=${_linear(slope, b2)}만',
          'y=${_linear(-slope, b1)}, y=${_linear(-slope, b2)}',
          'y=${_linear(slope, c)}, y=${_linear(slope, -c)}',
          '그러한 접선은 없다.',
          '그러한 접선은 무수히 많다.',
        ]),
        explanation:
            'f′(x)=3x²+${_fmt(q)}=${_fmt(slope)}에서 x=±$t이다. 두 접점에서 점-기울기식을 세우면 $pair이다.',
      );
    }
    if (mode == 1) {
      return _numberMc(
        typeId: 'd09_given_slope',
        stem: '곡선 y=$function에 접하고 기울기가 ${_fmt(slope)}인 접선의 개수는?',
        correct: 2,
        explanation: 'f′(x)=${_fmt(slope)}의 해가 x=$t, x=−$t로 서로 다르므로 접선은 2개이다.',
      );
    }
    if (mode == 2) {
      return _numberMc(
        typeId: 'd09_given_slope',
        stem: '곡선 y=$function에 접하고 기울기가 ${_fmt(slope)}인 두 접선의 y절편의 합은?',
        correct: b1 + b2,
        explanation:
            '두 접점 x=±$t에서 얻은 y절편은 ${_fmt(b1)}, ${_fmt(b2)}이므로 합은 ${_fmt(b1 + b2)}이다.',
      );
    }
    return _mc(
      typeId: 'd09_given_slope',
      stem:
          '곡선 y=$function에 접하고 기울기가 ${_fmt(slope)}인 접선을 하나만 구한 풀이를 바르게 고친 것은?',
      options: const [
        'f′(x)=m의 모든 해를 구한 뒤 각 접점에서 접선의 방정식을 세운다.',
        'f′(0)=m인지 확인하고 맞으면 한 직선만 구한다.',
        '기울기가 같으면 y절편은 모두 같으므로 한 직선만 남긴다.',
        '곡선이 삼차함수이면 같은 기울기의 접선은 항상 한 개이다.',
        '접점의 x좌표 대신 y절편을 f′에 대입한다.',
      ],
      explanation: '기울기가 주어졌을 때는 f′(x)=m의 모든 해가 접점 후보이다. 서로 다른 두 해를 빠뜨리면 안 된다.',
    );
  }

  static MathProblem _tangentParallelPerpendicular(Random random) {
    final mode = random.nextInt(4);
    final a = 1 + random.nextInt(3);
    final t = 1 + random.nextInt(3);
    final c = -5 + random.nextInt(11);
    final tangentSlope = 2 * a * t;
    final intercept = c - a * t * t;
    final function = _quadratic(a, 0, c);
    final parallel = mode.isEven;
    final relation = parallel ? '평행' : '수직';
    final reference = parallel
        ? _linear(tangentSlope, random.nextInt(7) - 3)
        : '${_fractionText(-1, tangentSlope)}x${_signed(random.nextInt(7) - 3)}';
    final targetSlope = tangentSlope;
    final targetT = t;
    final targetIntercept = c - a * targetT * targetT;
    if (mode == 0 || mode == 1) {
      return _mc(
        typeId: 'd09_parallel_perp',
        stem: '곡선 y=$function에 접하고 직선 y=$reference와 $relation인 접선의 방정식은?',
        options: _uniqueOptions('y=${_linear(targetSlope, targetIntercept)}', [
          'y=${_linear(-targetSlope, targetIntercept)}',
          'y=${_linear(targetSlope, targetIntercept + 1)}',
          'y=${_linear(targetSlope, c)}',
          'y=${_linear(targetSlope + 1, c)}',
          'y=${_linear(targetSlope - 1, targetIntercept)}',
          'y=${_linear(-targetSlope, targetIntercept + 1)}',
          'y=${_linear(targetSlope + 2, targetIntercept - 1)}',
        ]),
        explanation:
            '$relation인 두 직선의 기울기 관계를 먼저 적용한다. f′(x)=2·${_fmt(a)}x=${_fmt(targetSlope)}에서 접점을 구해 정리하면 y=${_linear(targetSlope, targetIntercept)}이다.',
      );
    }
    if (mode == 2) {
      return _numberMc(
        typeId: 'd09_parallel_perp',
        stem: '곡선 y=$function에 접하고 직선 y=$reference와 $relation인 접선의 y절편은?',
        correct: intercept,
        explanation:
            '$relation 조건에서 접선의 기울기는 ${_fmt(tangentSlope)}이다. f′(x)=${_fmt(tangentSlope)}에서 x=${_fmt(t)}이고 y절편은 ${_fmt(intercept)}이다.',
      );
    }
    return _mc(
      typeId: 'd09_parallel_perp',
      stem: '곡선 y=$function의 접선이 직선 y=$reference와 수직이라는 조건을 적용하는 방법으로 옳은 것은?',
      options: const [
        '두 기울기의 곱이 −1이 되도록 접선의 기울기를 정한다.',
        '두 기울기가 서로 같도록 접선의 기울기를 정한다.',
        '두 y절편의 곱이 −1이 되도록 정한다.',
        '두 기울기의 합이 0이 되도록 정한다.',
        '접점의 x좌표가 주어진 직선의 y절편과 같도록 정한다.',
      ],
      explanation: '서로 수직인 두 직선의 기울기 곱은 −1이다. 이 기울기를 f′(x)와 같게 두어 접점을 찾는다.',
    );
  }

  static MathProblem _tangentThroughPoint(Random random) {
    final mode = random.nextInt(4);
    final a = _nonZero(random, -4, 4);
    final c = -5 + random.nextInt(11);
    final slope = 2 * a;
    final intercept = c - a * a;
    final function = _quadratic(1, 0, c);
    if (mode == 0) {
      return _numberMc(
        typeId: 'd09_through_intercept',
        stem: '곡선 y=$function의 x=$a인 점에서의 접선이 점 (0,k)를 지날 때 k의 값은?',
        correct: intercept,
        explanation:
            '접선은 y=${_linear(slope, intercept)}이므로 (0,k)를 대입하면 k=${_fmt(intercept)}이다.',
      );
    }
    if (mode == 1) {
      return _numberMc(
        typeId: 'd09_through_intercept',
        stem: '곡선 y=$function의 x=$a인 점에서의 접선이 점 (1,k)를 지날 때 k의 값은?',
        correct: slope + intercept,
        explanation:
            '접선 y=${_linear(slope, intercept)}에 x=1을 대입하면 k=${_fmt(slope + intercept)}이다.',
      );
    }
    if (mode == 2) {
      return _mc(
        typeId: 'd09_through_intercept',
        stem: '곡선 y=$function의 x=$a인 점에서의 접선이 지나는 점은?',
        options: _uniqueOptions('(0,${_fmt(intercept)})', [
          '(0,${_fmt(c)})',
          '($a,${_fmt(intercept)})',
          '(1,${_fmt(intercept)})',
          '(0,${_fmt(a * a + c)})',
          '(${_fmt(intercept)},0)',
          '(2,${_fmt(intercept + 2 * slope + 1)})',
          '(−1,${_fmt(intercept - slope + 1)})',
          '(${_fmt(a)},${_fmt(a * a + c + 1)})',
          '(3,${_fmt(intercept + 3 * slope + 1)})',
        ]),
        explanation:
            '접선은 y=${_linear(slope, intercept)}이므로 x=0일 때 y=${_fmt(intercept)}이다.',
      );
    }
    return _mc(
      typeId: 'd09_through_intercept',
      stem: '곡선 y=$function 위 x=$a인 점의 접선이 점 (p,q)를 지나는지 확인하는 식은?',
      options: _uniqueOptions('q=${_fmt(slope)}(p−$a)+${_fmt(a * a + c)}', [
        'q=${_fmt(a * a + c)}(p−$a)+${_fmt(slope)}',
        'p=${_fmt(slope)}(q−$a)+${_fmt(a * a + c)}',
        'q=${_fmt(slope)}(p−${_fmt(a * a + c)})+$a',
        'q=p²+${_fmt(c)}만 확인한다.',
        'p+q=${_fmt(slope + intercept)}만 확인한다.',
      ]),
      explanation:
          '접선의 점-기울기식에 (p,q)를 대입해야 한다. 곡선 위에 있는지만 확인해서는 접선 위의 점인지 알 수 없다.',
    );
  }

  static MathProblem _lineTangencyCondition(Random random) {
    final mode = random.nextInt(4);
    final t = _nonZero(random, -4, 4);
    final c = -5 + random.nextInt(11);
    final slope = 2 * t;
    final k = c - t * t;
    final function = _quadratic(1, 0, c);
    if (mode == 0) {
      return _numberMc(
        typeId: 'd09_line_cond',
        stem: '직선 y=${_fmt(slope)}x+k가 곡선 y=$function에 접할 때 k의 값은?',
        correct: k,
        explanation:
            '두 식을 같게 한 x²−${_fmt(slope)}x+${_fmt(c)}−k=0이 중근을 가져야 한다. 판별식을 0으로 두면 k=${_fmt(k)}이다.',
      );
    }
    if (mode == 1) {
      return _mc(
        typeId: 'd09_line_cond',
        stem: '직선 y=${_fmt(slope)}x+k와 곡선 y=$function이 접하기 위한 조건으로 옳은 것은?',
        options: const [
          '두 식을 같게 하여 얻은 이차방정식의 판별식이 0이다.',
          '두 식을 같게 하여 얻은 이차방정식의 판별식이 양수이다.',
          '두 그래프의 y절편이 서로 같다.',
          '두 그래프의 교점이 정확히 두 개이다.',
          '직선의 기울기가 항상 0이다.',
        ],
        explanation: '이차곡선과 직선이 한 점에서 접하면 교점의 x좌표를 정하는 이차방정식이 중근을 갖는다.',
      );
    }
    if (mode == 2) {
      return _mc(
        typeId: 'd09_line_cond',
        stem: '곡선 y=$function과 직선 y=${_linear(slope, k)}의 접점을 구하는 방법은?',
        options: _uniqueOptions(
          'f′(x)=${_fmt(slope)}에서 x=$t를 구하고 두 식의 함숫값도 같은지 확인한다.',
          [
            'f(x)=0의 모든 해만 구한다.',
            '직선의 y절편 ${_fmt(k)}를 접점의 x좌표로 사용한다.',
            '두 그래프의 y절편만 비교한다.',
            '교점이 두 개인지 확인한다.',
            'f′(x)=0인 점만 찾는다.',
          ],
        ),
        explanation: '접점에서는 곡선과 직선의 값이 같고 기울기도 같다. 두 조건을 함께 확인해야 한다.',
      );
    }
    return _mc(
      typeId: 'd09_line_cond',
      stem: '“곡선 y=$function과 직선의 교점이 두 개이므로 두 점에서 접한다.”라는 설명을 바르게 고친 것은?',
      options: const [
        '서로 다른 두 교점이 있으면 일반적으로 각 교점에서 가로지르며, 접함은 값과 기울기가 같은지 따로 확인해야 한다.',
        '교점이 두 개이면 반드시 두 점 모두 접점이다.',
        '교점이 하나이면 기울기와 관계없이 언제나 접한다.',
        '직선과 이차곡선은 접할 수 없다.',
        'y절편이 같으면 모든 교점이 접점이다.',
      ],
      explanation: '교점의 개수만으로 접함을 판단하지 않는다. 접점에서는 같은 점을 지나고 기울기도 같아야 한다.',
    );
  }

  static MathProblem _twoCurvesTangency(Random random) {
    final mode = random.nextInt(4);
    final t = _nonZero(random, -3, 3);
    final m = _nonZero(random, -5, 5);
    final n = -5 + random.nextInt(11);
    final a = m - 2 * t;
    final b = n + t * t;
    final curve = _quadratic(1, a, b);
    final line = _linear(m, n);
    if (mode == 0) {
      return _numberMc(
        typeId: 'd09_two_curves',
        stem: '곡선 y=x²+ax+b와 직선 y=$line가 x=$t인 점에서 접할 때 ab의 값은?',
        correct: a * b,
        explanation:
            '기울기 조건 2·$t+a=${_fmt(m)}에서 a=${_fmt(a)}이고, 함숫값 조건에서 b=${_fmt(b)}이다. 따라서 ab=${_fmt(a * b)}이다.',
      );
    }
    if (mode == 1) {
      return _mc(
        typeId: 'd09_two_curves',
        stem: '곡선 y=x²+ax+b와 직선 y=$line가 x=$t인 점에서 접할 때 (a,b)는?',
        options: _uniqueOptions('(${_fmt(a)},${_fmt(b)})', [
          '(${_fmt(b)},${_fmt(a)})',
          '(${_fmt(-a)},${_fmt(b)})',
          '(${_fmt(a)},${_fmt(-b)})',
          '(${_fmt(a + 1)},${_fmt(b)})',
          '(${_fmt(a)},${_fmt(b + 1)})',
          '(${_fmt(a - 1)},${_fmt(b + 2)})',
          '(${_fmt(a + 2)},${_fmt(b - 1)})',
          '(${_fmt(-a - 1)},${_fmt(-b + 1)})',
        ]),
        explanation:
            '접점에서 두 함숫값과 두 기울기가 각각 같다는 두 식을 연립하면 (${_fmt(a)},${_fmt(b)})이다.',
      );
    }
    if (mode == 2) {
      return _mc(
        typeId: 'd09_two_curves',
        stem: '곡선 y=$curve와 직선 y=$line가 x=$t에서 접하는지 확인할 조건의 묶음은?',
        options: const [
          '두 함숫값이 같고 두 미분계수가 같다.',
          '두 함숫값만 같으면 된다.',
          '두 미분계수만 같으면 된다.',
          '두 y절편만 같으면 된다.',
          '두 식의 최고차항 계수만 같으면 된다.',
        ],
        explanation: '두 곡선이 한 점에서 접하려면 같은 점을 지나고 그 점에서 같은 기울기를 가져야 한다.',
      );
    }
    return _mc(
      typeId: 'd09_two_curves',
      stem: '곡선 y=x²+ax+b와 직선 y=$line가 x=$t에서 접한다. 함숫값 조건만 세운 풀이를 바르게 고친 것은?',
      options: _uniqueOptions('함숫값 조건과 함께 2·$t+a=${_fmt(m)}도 세운다.', [
        '함숫값 조건 대신 a=b만 세운다.',
        '기울기 조건 대신 a+b=${_fmt(m)}만 세운다.',
        'x=$t를 두 식에 대입하지 않는다.',
        '직선의 y절편만 곡선에 대입한다.',
        '두 식을 더해 0으로 둔다.',
      ]),
      explanation: '함숫값 일치는 교점 조건일 뿐이다. 접하려면 미분계수 일치 조건도 필요하다.',
    );
  }

  static MathProblem _tangentParameter(Random random) {
    final mode = random.nextInt(4);
    final p = _nonZero(random, -3, 3);
    final t = _nonZero(random, -3, 3);
    final n = -5 + random.nextInt(11);
    final m = 2 * p * t;
    final q = p * t * t + n;
    if (mode == 0) {
      return _numberMc(
        typeId: 'd09_param_const',
        stem: '직선 y=${_linear(m, n)}가 곡선 y=px²+q에 x=$t인 점에서 접할 때 p+q의 값은?',
        correct: p + q,
        explanation:
            '기울기 조건 2p·$t=${_fmt(m)}에서 p=${_fmt(p)}이고, 함숫값 조건에서 q=${_fmt(q)}이다. 따라서 p+q=${_fmt(p + q)}이다.',
      );
    }
    if (mode == 1) {
      return _mc(
        typeId: 'd09_param_const',
        stem: '직선 y=${_linear(m, n)}가 곡선 y=px²+q에 x=$t에서 접할 때 (p,q)는?',
        options: _uniqueOptions('(${_fmt(p)},${_fmt(q)})', [
          '(${_fmt(q)},${_fmt(p)})',
          '(${_fmt(-p)},${_fmt(q)})',
          '(${_fmt(p)},${_fmt(-q)})',
          '(${_fmt(p + 1)},${_fmt(q)})',
          '(${_fmt(p)},${_fmt(q + 1)})',
        ]),
        explanation: '접점에서의 기울기와 함숫값을 차례로 맞추면 p=${_fmt(p)}, q=${_fmt(q)}이다.',
      );
    }
    if (mode == 2) {
      return _mc(
        typeId: 'd09_param_const',
        stem:
            'f($t)=${_fmt(p * t * t + q)}, f′($t)=${_fmt(m)}이고 직선 y=${_linear(m, n)}가 x=$t에서 f의 그래프에 접한다. 반드시 성립하는 것은?',
        options: _uniqueOptions('f($t)=${_fmt(m * t + n)}', [
          'f(0)=${_fmt(m)}',
          'f′(0)=${_fmt(n)}',
          'f($t)=${_fmt(m)}',
          'f′($t)=${_fmt(n)}',
          'f(0)=f′(0)',
        ]),
        explanation: '접선은 접점을 지나므로 f($t)는 직선에 x=$t를 대입한 값과 같다.',
      );
    }
    return _mc(
      typeId: 'd09_param_const',
      stem: '직선 y=${_linear(m, n)}가 곡선 y=px²+q에 x=$t에서 접한다. 상수를 정하는 순서로 옳은 것은?',
      options: const [
        '기울기 일치로 p를 구한 뒤 함숫값 일치로 q를 구한다.',
        '두 y절편만 비교하여 p와 q를 정한다.',
        '함숫값 일치 조건 하나만으로 p와 q를 모두 정한다.',
        '기울기 일치 조건 하나만으로 p와 q를 모두 정한다.',
        '접점의 x좌표를 p와 q에 각각 대입한다.',
      ],
      explanation: '미지수가 둘이면 접점 통과와 기울기 일치라는 두 조건을 차례로 사용한다.',
    );
  }

  static MathProblem _crossingVsTangent(Random random) {
    final mode = random.nextInt(4);
    final a = _nonZero(random, -4, 4);
    final c = -5 + random.nextInt(11);
    final cubic = _integerPolynomial({3: 1, 1: a, 0: c});
    if (mode == 0) {
      return _mc(
        typeId: 'd09_cross_vs_tangent',
        stem:
            '곡선 y=x³+${_fmt(c)}과 직선 y=${_fmt(c)}가 x=0에서 만난다. 이에 대한 설명으로 옳은 것은?',
        options: const [
          '두 그래프는 x=0에서 기울기도 같으므로 직선은 접선이며, 접점에서 곡선을 가로지른다.',
          '접선은 곡선을 가로지를 수 없으므로 직선은 접선이 아니다.',
          '교점이 하나이므로 기울기를 확인하지 않아도 접선이다.',
          '직선의 기울기가 0이면 어떤 곡선에도 접할 수 없다.',
          '접점에서 곡선과 직선의 y값은 달라야 한다.',
        ],
        explanation: 'x=0에서 함숫값이 같고 곡선의 미분계수도 0이다. 접선은 접점에서 곡선을 가로지를 수도 있다.',
      );
    }
    if (mode == 1) {
      return _mc(
        typeId: 'd09_cross_vs_tangent',
        stem: '곡선 y=$cubic과 직선 y=${_fmt(c)}가 x=0에서 만난다. 이 직선이 접선인지 판단하는 방법은?',
        options: _uniqueOptions('곡선의 미분계수 f′(0)=${_fmt(a)}와 직선의 기울기 0을 비교한다.', [
          '교점이 하나인지 여부만 확인한다.',
          '두 그래프의 y절편만 같으면 접선으로 판단한다.',
          '곡선이 삼차함수이면 항상 접선으로 판단한다.',
          '직선이 수평이면 항상 접선으로 판단한다.',
          '교점의 x좌표와 y좌표를 더해 판단한다.',
        ]),
        explanation:
            '같은 점을 지나더라도 기울기가 다르면 접선이 아니다. 여기서는 f′(0)=${_fmt(a)}이므로 a≠0일 때 접선이 아니다.',
      );
    }
    if (mode == 2) {
      return _mc(
        typeId: 'd09_cross_vs_tangent',
        stem: '접선과 교점에 대한 설명으로 옳은 것은? (곡선의 식은 y=$cubic이다.)',
        options: const [
          '접선은 접점 외의 다른 점에서 곡선과 다시 만날 수 있다.',
          '접선과 곡선의 교점은 언제나 접점 하나뿐이다.',
          '접선은 접점에서 곡선을 절대로 가로지를 수 없다.',
          '교점이 하나이면 기울기를 확인하지 않아도 접선이다.',
          '두 그래프의 기울기가 같으면 같은 점을 지나지 않아도 접한다.',
        ],
        explanation:
            '접함은 접점에서의 값과 기울기로 판단한다. 접선이 곡선을 가로지르거나 다른 점에서 다시 만나는 일도 가능하다.',
      );
    }
    return _mc(
      typeId: 'd09_cross_vs_tangent',
      stem: '“곡선 y=$cubic과 직선이 한 점에서만 만나므로 그 직선은 접선이다.”라는 판단을 바르게 고친 것은?',
      options: const [
        '교점 개수만으로는 부족하며, 그 점에서 두 그래프의 기울기가 같은지도 확인해야 한다.',
        '교점이 하나이면 언제나 접선이므로 원래 판단이 옳다.',
        '교점이 홀수 개이면 언제나 접선이다.',
        '삼차곡선에는 접선이 존재하지 않는다.',
        '직선의 y절편만 곡선의 상수항과 같으면 접선이다.',
      ],
      explanation: '교점은 같은 점을 지난다는 조건만 알려 준다. 접선인지 판단하려면 기울기 일치까지 확인해야 한다.',
    );
  }

  static MathProblem _theoremHypothesis(Random random) {
    final mode = random.nextInt(4);
    final h = -5 + random.nextInt(11);
    final span = 1 + random.nextInt(4);
    final a = h - span;
    final b = h + span;
    if (mode == 0) {
      return _mc(
        typeId: 'd10_hypothesis',
        stem: 'f(x)=|${_difference('x', h)}|에 구간 [$a,$b]에서 롤의 정리를 적용할 수 있는가?',
        options: const [
          '끝값은 같고 연속이지만 내부에서 미분가능하지 않아 적용할 수 없다.',
          '끝값이 같으므로 다른 조건과 관계없이 적용할 수 있다.',
          '내부에서 연속이므로 적용할 수 있다.',
          '양 끝점에서 미분가능하지 않아 적용할 수 없다.',
          '수평 접선이 보이지 않으므로 가정을 확인하지 않아도 적용할 수 없다.',
        ],
        explanation:
            '절댓값 함수는 x=$h에서 꺾인다. 이 점은 열린 구간 ($a,$b) 안에 있으므로 내부 미분가능 조건을 만족하지 않는다.',
      );
    }
    if (mode == 1) {
      final end = 2 + random.nextInt(6);
      final changed = end * end - 1 - random.nextInt(4);
      return _mc(
        typeId: 'd10_hypothesis',
        stem:
            'g(x)는 0≤x<$end에서 g(x)=x²이고 g($end)=$changed이다. [0,$end]에서 평균값 정리를 적용할 수 있는가?',
        options: _uniqueOptions('x=$end에서 연속이 아니므로 적용할 수 없다.', [
          '열린 구간에서 미분가능하므로 반드시 적용할 수 있다.',
          '끝값이 다르므로 적용할 수 없다.',
          '다항식 조각을 사용했으므로 반드시 적용할 수 있다.',
          '양 끝점에서 미분가능하지 않으므로 적용할 수 없다.',
          '평균변화율을 계산할 수 있으므로 반드시 적용할 수 있다.',
        ]),
        explanation:
            'x=$end에서 왼쪽 극한은 ${end * end}이지만 함수값은 $changed이다. 닫힌 구간의 연속 조건이 깨진다.',
      );
    }
    if (mode == 2) {
      final left = -4 + random.nextInt(7);
      final right = left + 2 + random.nextInt(5);
      return _mc(
        typeId: 'd10_hypothesis',
        stem: '함수 f에 구간 [$left,$right]에서 평균값 정리를 적용하기 위해 따로 확인할 필요가 없는 것은?',
        options: const [
          '양 끝점에서 미분가능한지',
          '닫힌 구간에서 연속인지',
          '열린 구간에서 미분가능한지',
          '왼쪽 끝점이 오른쪽 끝점보다 작은지',
          '결론의 점 c가 열린 구간 안에 놓이는지',
        ],
        explanation:
            '평균값 정리는 닫힌 구간의 연속과 열린 구간의 미분가능을 요구한다. 양 끝점의 미분가능은 요구하지 않는다.',
      );
    }
    return _mc(
      typeId: 'd10_hypothesis',
      stem:
          '구간 [$a,$b]에서 평균변화율과 같은 미분계수를 갖는 내부점 하나를 찾았다. 이 사실만으로 옳게 말할 수 있는 것은?',
      options: const [
        '그 등식을 만족하는 내부점이 존재한다는 사실만 확인된다.',
        '닫힌 구간 전체에서 연속임이 자동으로 확인된다.',
        '열린 구간의 모든 점에서 미분가능함이 자동으로 확인된다.',
        '평균값 정리의 모든 가정이 자동으로 확인된다.',
        '그 내부점은 반드시 구간의 중점이다.',
      ],
      explanation: '결론을 만족하는 점 하나의 존재만으로 구간 전체의 가정을 거꾸로 추론할 수 없다.',
    );
  }

  static MathProblem _theoremFindC(Random random) {
    final mode = random.nextInt(4);
    final h = -6 + random.nextInt(13);
    final span = 1 + random.nextInt(4);
    if (mode == 0) {
      final a = h - span;
      final b = h + span;
      final p = -5 + random.nextInt(11);
      final q = -6 + random.nextInt(13);
      final function = _quadratic(1, p, q);
      return _numberMc(
        typeId: 'd10_find_c',
        stem: 'f(x)=$function에 [$a,$b]에서 평균값 정리를 적용할 때 결론을 만족하는 c는?',
        correct: h,
        explanation:
            '평균변화율은 ${_fmt(a + b + p)}이고 f′(c)=2c${p == 0
                ? ''
                : p > 0
                ? '+$p'
                : '−${p.abs()}'}이다. 두 값을 같게 두면 c=$h이다.',
      );
    }
    if (mode == 1) {
      final a = h - 2 * span;
      final b = h + span;
      final u = _difference('x', h);
      return _numberMc(
        typeId: 'd10_find_c',
        stem:
            'f(x)=($u)³−${3 * span * span}($u)에 [$a,$b]에서 롤의 정리를 적용할 때 내부점 c는?',
        correct: h - span,
        explanation:
            '양 끝값은 같고 f′(x)=3($u)²−${3 * span * span}이다. 후보 x=${_fmt(h - span)}, ${_fmt(h + span)} 중 열린 구간 안의 값은 ${_fmt(h - span)}이다.',
      );
    }
    if (mode == 2) {
      final slope = _nonZero(random, -6, 6);
      final intercept = -8 + random.nextInt(17);
      final a = h - span;
      final b = h + span + 1;
      return _mc(
        typeId: 'd10_find_c',
        stem:
            'f(x)=${_linear(slope, intercept)}에 [$a,$b]에서 평균값 정리를 적용한다. 결론을 만족하는 c의 개수에 대한 설명은?',
        options: const [
          '열린 구간의 모든 점이 조건을 만족하므로 무수히 많다.',
          '구간의 중점 하나뿐이다.',
          '왼쪽 끝점 하나뿐이다.',
          '오른쪽 끝점 하나뿐이다.',
          '조건을 만족하는 점이 없다.',
        ],
        explanation: '일차함수의 평균변화율과 도함수는 어디서나 같은 상수이므로 모든 내부점이 조건을 만족한다.',
      );
    }
    final a = h - span;
    final b = h + span + 2;
    return _mc(
      typeId: 'd10_find_c',
      stem: 'f가 [$a,$b]에서 평균값 정리의 가정을 만족할 때 내부점 c가 만족해야 하는 식은?',
      options: _uniqueOptions('f′(c)=(f($b)−f($a))/${b - a}', [
        'f′(c)=(f($a)+f($b))/2',
        'f(c)=(f($b)−f($a))/${b - a}',
        'f′(c)=f($b)−f($a)',
        'f′(c)=(f($b)+f($a))/${a + b}',
        'f(c)=0',
      ]),
      explanation: '끝점의 함수값 변화량을 x의 변화량으로 나눈 평균변화율과 f′(c)를 같게 둔다.',
    );
  }

  static MathProblem _theoremErrorCorrection(Random random) {
    final mode = random.nextInt(4);
    final a = -3 + random.nextInt(5);
    final b = a + 2 + random.nextInt(4);
    final p = -4 + random.nextInt(9);
    final q = 1 + random.nextInt(7);
    final fa = a * a + p * a + q;
    final fb = b * b + p * b + q;
    final rate = a + b + p;
    final c = a + (b - a) / 2;
    final cText = c == c.roundToDouble() ? '${c.toInt()}' : '${(a + b)}/2';
    if (mode == 0) {
      return _mc(
        typeId: 'd10_fix_error',
        stem:
            'f(x)=${_quadratic(1, p, q)}에 [$a,$b]에서 평균값 정리를 적용하며 끝값 $fa와 $fb의 평균을 f′(c)와 같게 두었다. 올바른 교정은?',
        options: _uniqueOptions(
          'f′(c)=($fb−$fa)/($b−$a)=${_fmt(rate)}로 두어 c=$cText를 구한다.',
          [
            '끝값의 평균을 사용했으므로 원래 풀이가 옳다.',
            'f(c)=($fb−$fa)/($b−$a)로 두어야 한다.',
            'f′(c)=$fb−$fa로 두어야 한다.',
            'c=($a+$b)/2를 먼저 정한 뒤 가정을 확인하지 않는다.',
            '끝값이 다르므로 평균값 정리를 적용할 수 없다.',
          ],
        ),
        explanation: '평균값 정리의 평균은 함숫값의 산술평균이 아니라 평균변화율이다.',
      );
    }
    if (mode == 1) {
      return _mc(
        typeId: 'd10_fix_error',
        stem: '“평균값 정리의 c는 항상 구간 [$a,$b]의 중점이다.”라는 설명을 바르게 고친 것은?',
        options: const [
          'c는 평균변화율과 같은 미분계수를 갖는 내부점이며 중점일 필요는 없다.',
          'c는 언제나 두 끝점 중 하나이다.',
          'c는 함수값이 두 끝값의 평균인 점이다.',
          'c는 도함수가 0인 점이다.',
          'c는 구간 밖에서도 선택할 수 있다.',
        ],
        explanation: '정리는 c의 존재와 등식만 보장하고 위치를 중점으로 정하지 않는다.',
      );
    }
    if (mode == 2) {
      return _mc(
        typeId: 'd10_fix_error',
        stem:
            '[$a,$b]에서 f′(c)=$rate인 한 점을 찾은 뒤 “평균값 정리의 가정도 모두 확인되었다.”고 했다. 오류는?',
        options: const [
          '결론을 만족하는 한 점의 존재로 구간 전체의 연속·미분가능을 역추론했다.',
          '미분계수를 사용했으므로 오류이다.',
          '내부점을 찾았으므로 오류이다.',
          '평균변화율과 미분계수를 비교했으므로 오류이다.',
          '끝점의 함수값을 사용해야 하는데 사용하지 않아 오류이다.',
        ],
        explanation: '가정은 따로 확인해야 한다. 결론의 성립만으로 정리의 가정이 자동으로 따라오지 않는다.',
      );
    }
    return _mc(
      typeId: 'd10_fix_error',
      stem:
          '평균값 정리가 [$a,$b]에서 어떤 c의 존재를 보장하자 “모든 내부점에서 f′(x)=$rate이다.”라고 결론 내렸다. 올바른 교정은?',
      options: const [
        '적어도 한 내부점에서 등식이 성립한다는 뜻이며 모든 내부점을 뜻하지 않는다.',
        '모든 내부점에서 등식이 성립한다는 원래 결론이 옳다.',
        '양 끝점에서만 등식이 성립한다.',
        '구간 밖의 모든 점에서 등식이 성립한다.',
        '도함수가 존재하지 않는다는 뜻이다.',
      ],
      explanation: '존재 정리는 조건을 만족하는 점이 하나 이상 있음을 말한다.',
    );
  }

  static MathProblem _meanValueInequality(Random random) {
    final mode = random.nextInt(4);
    final a = -4 + random.nextInt(7);
    final length = 2 + random.nextInt(6);
    final b = a + length;
    final bound = 1 + random.nextInt(7);
    final start = -10 + random.nextInt(21);
    if (mode == 0) {
      return _numberMc(
        typeId: 'd10_mvt_inequality',
        stem:
            'f가 [$a,$b]에서 평균값 정리의 가정을 만족하고 모든 내부점에서 f′(x)≤$bound이다. f($a)=$start일 때 f($b)의 가능한 최댓값은?',
        correct: start + bound * length,
        explanation:
            '평균값 정리에 의해 f($b)−f($a)≤$bound×${b - a}=${bound * length}이다.',
      );
    }
    if (mode == 1) {
      final end = start + bound * length + 1 + random.nextInt(5);
      return _mc(
        typeId: 'd10_mvt_inequality',
        stem:
            'f가 [$a,$b]에서 평균값 정리의 가정을 만족하고 f($a)=$start, f($b)=$end이다. 모든 내부점에서 f′(x)≤$bound라는 조건과 양립하는가?',
        options: _uniqueOptions(
          '평균변화율이 ${_fractionText(end - start, b - a)}이고 $bound보다 크므로 양립하지 않는다.',
          [
            '끝값이 다르므로 평균값 정리를 적용할 수 없다.',
            '평균변화율과 도함수의 범위는 관계없으므로 양립한다.',
            '한 내부점의 기울기만 $bound 이하면 되므로 양립한다.',
            '함숫값이 모두 정수이므로 양립한다.',
            '구간 길이가 ${b - a}이므로 언제나 양립한다.',
          ],
        ),
        explanation: '평균값 정리는 평균변화율과 같은 미분계수를 갖는 내부점을 보장하므로 도함수의 상한과 충돌한다.',
      );
    }
    if (mode == 2) {
      return _numberMc(
        typeId: 'd10_mvt_inequality',
        stem:
            'f가 [$a,$b]에서 평균값 정리의 가정을 만족하고 모든 내부점에서 f′(x)≥$bound이다. f($a)=$start일 때 f($b)의 가능한 최솟값은?',
        correct: start + bound * length,
        explanation: '평균변화율도 $bound 이상이므로 f($b)−f($a)≥${bound * length}이다.',
      );
    }
    return _mc(
      typeId: 'd10_mvt_inequality',
      stem:
          'f가 [$a,$b]에서 평균값 정리의 가정을 만족하고 모든 내부점에서 |f′(x)|≤$bound이다. 반드시 성립하는 것은?',
      options: _uniqueOptions('|f($b)−f($a)|≤${bound * length}', [
        '|f($b)−f($a)|≥${bound * length}',
        'f($b)=f($a)',
        'f′(x)=0',
        'f($b)−f($a)=$bound',
        '|f($b)+f($a)|≤$bound',
      ]),
      explanation: '|평균변화율|≤$bound이므로 양변에 구간 길이 ${b - a}를 곱하면 된다.',
    );
  }

  static MathProblem _meanValueAuxiliary(Random random) {
    final mode = random.nextInt(4);
    final h = -5 + random.nextInt(11);
    final a = h - 1;
    final b = h + 2;
    final u = _difference('x', h);
    final line = h == 0 ? '3x+2' : '3($u)+2';
    if (mode == 0) {
      return _mc(
        typeId: 'd10_aux_function',
        stem: 'f(x)=($u)³의 구간 [$a,$b]에서 두 끝점을 잇는 직선 L(x)는?',
        options: _uniqueOptions(line, [
          h == 0 ? 'x+2' : '($u)+2',
          h == 0 ? '3x−2' : '3($u)−2',
          h == 0 ? '2x+3' : '2($u)+3',
          h == 0 ? '3x+3' : '3($u)+3',
          'x³',
        ]),
        explanation: '끝점에서 u=−1, 2이고 함수값은 −1, 8이므로 할선 기울기는 3, u절편은 2이다.',
      );
    }
    if (mode == 1) {
      return _mc(
        typeId: 'd10_aux_function',
        stem: 'f(x)=($u)³, L(x)=$line일 때 F(x)=f(x)−L(x)는?',
        options: _uniqueOptions('($u)³−3($u)−2', [
          '($u)³+3($u)+2',
          '($u)³−3($u)+2',
          '($u)³−2($u)−3',
          '3($u)−2',
          '($u)²−3($u)−2',
        ]),
        explanation: '원래 함수에서 끝점을 잇는 직선을 빼면 F($a)=F($b)=0이 된다.',
      );
    }
    if (mode == 2) {
      return _numberMc(
        typeId: 'd10_aux_function',
        stem: 'F(x)=($u)³−3($u)−2에 [$a,$b]에서 롤의 정리를 적용할 때 내부점 c는?',
        correct: h + 1,
        explanation:
            'F′(x)=3($u)²−3=0의 후보는 ${_fmt(h - 1)}, ${_fmt(h + 1)}이다. 첫째는 끝점이므로 내부점은 ${_fmt(h + 1)}이다.',
      );
    }
    return _mc(
      typeId: 'd10_aux_function',
      stem: '구간 [$a,$b]에서 f와 끝점 할선 L로 F=f−L을 만드는 까닭은?',
      options: const [
        'F의 두 끝값을 0으로 같게 만들어 롤의 정리를 적용하기 위해서이다.',
        'F를 반드시 상수함수로 만들기 위해서이다.',
        'f의 끝값을 서로 다르게 만들기 위해서이다.',
        '할선의 기울기를 0으로 만들기 위해서이다.',
        'f가 연속인지 확인하지 않아도 되게 만들기 위해서이다.',
      ],
      explanation:
          'F(a)=F(b)=0이면 롤의 정리로 F′(c)=0을 얻고, 이는 f′(c)=L′(c)라는 평균값 정리의 결론이다.',
    );
  }

  static MathProblem _readExtremum(Random random) {
    final mode = random.nextInt(4);
    final p = -5 + random.nextInt(7);
    final q = p + 1 + random.nextInt(5);
    final positive = random.nextBool();
    final lead = positive ? 1 : -1;
    final derivative =
        '${lead < 0 ? '−' : ''}(${_difference('x', p)})(${_difference('x', q)})';
    final maxX = positive ? p : q;
    final minX = positive ? q : p;
    if (mode == 0) {
      return _mc(
        typeId: 'd11_read_extremum',
        stem:
            '다항함수 f의 도함수가 f′(x)=$derivative이다. 극대가 되는 x값과 극소가 되는 x값을 순서대로 나타낸 것은?',
        options: _uniqueOptions('(${_fmt(maxX)},${_fmt(minX)})', [
          '(${_fmt(minX)},${_fmt(maxX)})',
          '(${_fmt(p)},${_fmt(p)})',
          '(${_fmt(q)},${_fmt(q)})',
          '(${_fmt(-p)},${_fmt(-q)})',
          '극값이 없다.',
        ]),
        explanation: '도함수의 부호가 양수→음수이면 극대, 음수→양수이면 극소이다.',
      );
    }
    if (mode == 1) {
      return _numberMc(
        typeId: 'd11_read_extremum',
        stem: 'f′(x)=$derivative일 때 f가 극값을 갖는 x값의 개수는?',
        correct: 2,
        explanation: '서로 다른 두 근 $p, $q에서 도함수 부호가 각각 바뀌므로 극값은 2개이다.',
      );
    }
    if (mode == 2) {
      final interval = positive ? '($p,$q)' : '(−∞,$p), ($q,∞)';
      return _mc(
        typeId: 'd11_read_extremum',
        stem: 'f′(x)=$derivative일 때 f가 감소하는 구간은?',
        options: _uniqueOptions(interval, [
          positive ? '(−∞,$p), ($q,∞)' : '($p,$q)',
          '(−∞,$q)',
          '($p,∞)',
          '실수 전체',
          '감소 구간이 없다.',
        ]),
        explanation: 'f′(x)<0인 구간에서 원함수 f가 감소한다.',
      );
    }
    return _mc(
      typeId: 'd11_read_extremum',
      stem: 'f′(x)=$derivative의 부호표를 읽을 때 옳은 설명은?',
      options: _uniqueOptions('x=${_fmt(maxX)}에서 극대, x=${_fmt(minX)}에서 극소이다.', [
        '두 점에서 모두 극대이다.',
        '두 점에서 모두 극소이다.',
        '도함수가 0인 두 점 모두 극값이 아니다.',
        '원함수의 함수값 부호를 알아야만 극대·극소를 구분할 수 있다.',
        '도함수 그래프가 증가하면 원함수도 항상 증가한다.',
      ]),
      explanation: '극값의 종류는 도함수의 양옆 부호 변화로 판단한다.',
    );
  }

  static MathProblem _notExtremum(Random random) {
    final mode = random.nextInt(4);
    final a = -6 + random.nextInt(13);
    final scale = 1 + random.nextInt(5);
    if (mode == 0) {
      return _mc(
        typeId: 'd11_not_extremum',
        stem: 'f′(x)=$scale(${_difference('x', a)})²일 때 x=$a에서의 극값 판정은?',
        options: const [
          '도함수 부호가 양옆에서 바뀌지 않으므로 극값이 아니다.',
          '미분계수가 0이므로 반드시 극대이다.',
          '미분계수가 0이므로 반드시 극소이다.',
          '원함수값이 0이므로 극대이면서 극소이다.',
          '도함수가 존재하지 않으므로 판정할 수 없다.',
        ],
        explanation: '도함수는 x=$a의 양옆에서 모두 양수라 증가 상태가 이어진다.',
      );
    }
    if (mode == 1) {
      return _mc(
        typeId: 'd11_not_extremum',
        stem: 'f(x)=(${_difference('x', a)})³+$scale에서 x=$a에 대한 설명으로 옳은 것은?',
        options: const [
          '수평 접선은 있지만 양옆에서 증가하므로 극값이 아니다.',
          '수평 접선이 있으므로 극대이다.',
          '수평 접선이 있으므로 극소이다.',
          '그 점에서 미분가능하지 않다.',
          '그 점의 함수값이 0이므로 극값이 아니다.',
        ],
        explanation: 'f′(x)=3(x−a)²은 양옆에서 양수이다. f′(a)=0은 극값의 충분조건이 아니다.',
      );
    }
    if (mode == 2) {
      return _mc(
        typeId: 'd11_not_extremum',
        stem: '“f′($a)=0이므로 f는 x=$a에서 극값을 갖는다.”라는 풀이에서 빠진 확인은?',
        options: const [
          'x=a의 양옆에서 도함수의 부호가 바뀌는지 확인해야 한다.',
          'f(a)가 양수인지 확인해야 한다.',
          'f(a)가 0인지 확인해야 한다.',
          '도함수의 값이 가장 큰지 확인해야 한다.',
          'x=a가 정수인지 확인해야 한다.',
        ],
        explanation: '미분계수 0만으로는 극값을 확정할 수 없고 양옆의 증감 변화가 필요하다.',
      );
    }
    return _numberMc(
      typeId: 'd11_not_extremum',
      stem:
          'f′(x)=(${_difference('x', a)})²(${_difference('x', a + scale)})일 때 도함수가 0인 점 중 극값이 아닌 점의 개수는?',
      correct: 1,
      explanation: 'x=$a는 짝수 중근이라 부호가 바뀌지 않고, 다른 근에서는 부호가 바뀐다.',
    );
  }

  static MathProblem _constantExtremum(Random random) {
    final mode = random.nextInt(4);
    final p = -4 + random.nextInt(5);
    final q = p + 2 * (1 + random.nextInt(3));
    final a = -3 * (p + q) ~/ 2;
    final b = 3 * p * q;
    final c = -7 + random.nextInt(15);
    if (mode == 0) {
      return _numberMc(
        typeId: 'd11_const_extremum',
        stem: 'f(x)=x³+ax²+bx+$c가 x=$p와 x=$q에서 극값을 가질 때 a+b는?',
        correct: a + b,
        explanation: 'f′(x)=3(x−$p)(x−$q)와 계수를 비교하면 a=$a, b=$b이다.',
      );
    }
    if (mode == 1) {
      return _mc(
        typeId: 'd11_const_extremum',
        stem: 'f(x)=x³+ax²+bx+$c가 x=$p와 x=$q에서 극값을 가질 때 (a,b)는?',
        options: _uniqueOptions('(${_fmt(a)},${_fmt(b)})', [
          '(${_fmt(-a)},${_fmt(b)})',
          '(${_fmt(a)},${_fmt(-b)})',
          '(${_fmt(b)},${_fmt(a)})',
          '(${_fmt(p + q)},${_fmt(p * q)})',
          '(0,0)',
        ]),
        explanation: '두 극점에서는 f′가 0이므로 f′(x)=3(x−p)(x−q)로 놓고 비교한다.',
      );
    }
    if (mode == 2) {
      return _mc(
        typeId: 'd11_const_extremum',
        stem: '삼차함수 f가 x=$p에서 극대, x=$q에서 극소일 때 도함수의 인수 꼴로 알맞은 것은?',
        options: _uniqueOptions(
          '3(${_difference('x', p)})(${_difference('x', q)})',
          [
            '−3(${_difference('x', p)})(${_difference('x', q)})',
            '3(${_difference('x', p)})²',
            '3(${_difference('x', q)})²',
            '(${_difference('x', p + q)})',
            '3x²',
          ],
        ),
        explanation: '최고차항이 양수인 삼차함수는 왼쪽 극대점과 오른쪽 극소점 사이에서 도함수가 음수이다.',
      );
    }
    return _numberMc(
      typeId: 'd11_const_extremum',
      stem:
          'f(x)=x³+${_fmt(a)}x²+${_fmt(b)}x+c가 x=$p에서 극댓값 ${_fmt(p * p * p + a * p * p + b * p + c)}을 가질 때 c는?',
      correct: c,
      explanation: '주어진 극댓값 식에 x=$p를 대입해 상수항 c를 정한다.',
    );
  }

  /// f′(x)=3px²+2ax+q의 판별식 조건 a²≤3pq가 정수 경계 ±bound가 되는 (p, q, bound).
  /// q≤100, bound≤30이 되도록 고른다.
  static (int, int, int) _cubicBoundTriple(Random random) {
    final choices = <(int, int, int)>[
      for (var r = 1; r <= 5; r++) (1, 3 * r * r, 3 * r),
      for (var s = 1; s <= 4; s++) (2, 6 * s * s, 6 * s),
      for (var r = 1; r <= 10; r++) (3, r * r, 3 * r),
    ];
    return choices[random.nextInt(choices.length)];
  }

  static MathProblem _monotoneCondition(Random random) {
    final mode = random.nextInt(4);
    final (p, q, bound) = _cubicBoundTriple(random);
    final r = bound ~/ 3;
    if (mode == 0) {
      final d = (1 + random.nextInt(9)) * (random.nextBool() ? 1 : -1);
      final lead = p == 1 ? '' : '$p';
      return _mc(
        typeId: 'd11_monotone_cond',
        stem: 'f(x)=${lead}x³+ax²+${q}x${d > 0 ? '+' : '−'}${d.abs()}이 실수 전체에서 증가하도록 하는 a의 범위는?',
        options: _uniqueOptions('${_fmt(-bound)}≤a≤${_fmt(bound)}', [
          '${_fmt(-bound)}<a<${_fmt(bound)}',
          'a≤${_fmt(-bound)} 또는 a≥${_fmt(bound)}',
          '${_fmt(-r)}≤a≤${_fmt(r)}',
          'a≥0',
          '모든 실수',
        ]),
        explanation:
            'f′(x)=${3 * p}x²+2ax+$q≥0이어야 하므로 판별식에서 a²≤${3 * p * q}, 곧 ${_fmt(-bound)}≤a≤${_fmt(bound)}이다.',
      );
    }
    if (mode == 1) {
      return _mc(
        typeId: 'd11_monotone_cond',
        stem: '실수 전체에서 증가하는 미분가능한 함수 f에 대해 반드시 성립하는 조건은?',
        options: const [
          '모든 x에서 f′(x)≥0이다.',
          '모든 x에서 f(x)≥0이다.',
          '모든 x에서 f′(x)>0이다.',
          'f′(x)=0인 점이 없어야 한다.',
          '극값을 반드시 하나 갖는다.',
        ],
        explanation: '도함수가 0인 점이 일부 있어도 부호가 음수가 되지 않으면 증가할 수 있다.',
      );
    }
    if (mode == 2) {
      final k = -6 + random.nextInt(13);
      return _mc(
        typeId: 'd11_monotone_cond',
        stem: 'f′(x)=(${_difference('x', k)})²일 때 f의 증감에 대한 설명으로 옳은 것은?',
        options: const [
          '실수 전체에서 증가하며 도함수가 0인 점 하나가 있어도 모순이 아니다.',
          '도함수가 0인 점에서 반드시 극대이다.',
          '도함수가 0인 점에서 반드시 극소이다.',
          '도함수가 0인 점을 기준으로 감소에서 증가로 바뀐다.',
          '실수 전체에서 감소한다.',
        ],
        explanation: '도함수는 모든 실수에서 0 이상이고 근의 양옆에서도 양수이다.',
      );
    }
    return _numberMc(
      typeId: 'd11_monotone_cond',
      stem: '정수 a에 대해 −$bound≤a≤$bound일 때 가능한 a의 개수는?',
      correct: 2 * bound + 1,
      explanation: '양 끝값을 포함하는 연속된 정수의 개수는 $bound−(−$bound)+1이다.',
    );
  }

  static MathProblem _noExtremumCondition(Random random) {
    final mode = random.nextInt(4);
    final shift = 1 + random.nextInt(10);
    final (p, q, bound) = _cubicBoundTriple(random);
    if (mode == 0) {
      return _mc(
        typeId: 'd11_no_extremum',
        stem: 'f′(x)=${3 * p}x²+2ax+$q일 때 f가 극값을 갖지 않도록 하는 a의 범위는?',
        options: _uniqueOptions('${_fmt(-bound)}≤a≤${_fmt(bound)}', [
          '${_fmt(-bound)}<a<${_fmt(bound)}',
          'a≤${_fmt(-bound)} 또는 a≥${_fmt(bound)}',
          '${_fmt(-bound ~/ 3)}≤a≤${_fmt(bound ~/ 3)}',
          'a=0',
          '모든 실수',
        ]),
        explanation: '도함수의 부호가 바뀌지 않으려면 판별식이 0 이하이어야 하며 중근인 경계도 포함한다.',
      );
    }
    if (mode == 1) {
      return _mc(
        typeId: 'd11_no_extremum',
        stem: '삼차함수가 극값을 갖지 않을 조건을 도함수의 판별식 D로 나타낸 것은?',
        options: const ['D≤0', 'D<0', 'D=0', 'D>0', 'D≥0'],
        explanation: 'D<0이면 실근이 없고 D=0이면 중근에서 부호가 바뀌지 않으므로 모두 극값이 없다.',
      );
    }
    if (mode == 2) {
      return _mc(
        typeId: 'd11_no_extremum',
        stem: 'f′(x)=3(${_difference('x', shift)})²일 때 f의 극값에 대한 설명으로 옳은 것은?',
        options: const [
          '도함수의 중근에서 부호가 바뀌지 않아 극값이 없다.',
          '중근에서 반드시 극대이다.',
          '중근에서 반드시 극소이다.',
          '도함수가 0이므로 극대와 극소를 모두 갖는다.',
          '미분가능하지 않아 판정할 수 없다.',
        ],
        explanation: '중근의 양옆에서 도함수는 같은 부호이다.',
      );
    }
    return _numberMc(
      typeId: 'd11_no_extremum',
      stem: '정수 a가 ${_fmt(-bound)}≤a≤${_fmt(bound)}를 만족할 때 가능한 값의 개수는?',
      correct: 2 * bound + 1,
      explanation: '경계값을 포함하므로 정수의 개수는 ${2 * bound + 1}개이다.',
    );
  }

  static MathProblem _productExtremum(Random random) {
    final mode = random.nextInt(4);
    final k = 1 + random.nextInt(5);
    final f1 = 2 + random.nextInt(9);
    final value = (1 + k) * f1;
    final fp1 = -3 * f1 ~/ (1 + k);
    if ((3 * f1) % (1 + k) != 0) return _productExtremum(random);
    if (mode == 0) {
      return _numberMc(
        typeId: 'd11_product_extremum',
        stem: 'g(x)=(x³+$k)f(x)가 x=1에서 극값 $value를 가질 때 f(1)−f′(1)은?',
        correct: f1 - fp1,
        explanation:
            'g(1)=${1 + k}f(1)=$value, g′(1)=3f(1)+${1 + k}f′(1)=0을 차례로 사용한다.',
      );
    }
    if (mode == 1) {
      return _numberMc(
        typeId: 'd11_product_extremum',
        stem: 'g(x)=(x³+$k)f(x)가 x=1에서 극값 $value를 가질 때 f(1)은?',
        correct: f1,
        explanation: 'g(1)=${1 + k}f(1)=$value이므로 f(1)=$f1이다.',
      );
    }
    if (mode == 2) {
      return _numberMc(
        typeId: 'd11_product_extremum',
        stem: 'g(x)=(x³+$k)f(x)가 x=1에서 극값 $value를 가질 때 f′(1)은?',
        correct: fp1,
        explanation: '극값 조건 g′(1)=3f(1)+${1 + k}f′(1)=0을 사용한다.',
      );
    }
    return _mc(
      typeId: 'd11_product_extremum',
      stem: 'g(x)=(x³+$k)f(x)가 x=1에서 극값을 가질 때 사용하는 식으로 옳은 것은?',
      options: _uniqueOptions('3f(1)+${1 + k}f′(1)=0', [
        '${1 + k}f(1)+3f′(1)=0',
        'f(1)+f′(1)=0',
        '3f(1)f′(1)=0',
        '${1 + k}f′(1)=1',
        'f′(1)=0',
      ]),
      explanation: '곱의 미분법으로 g′(1)=3f(1)+(1+k)f′(1)이고 극값에서 0이다.',
    );
  }

  static String _superscript(int value) => switch (value) {
    0 => '⁰',
    1 => '',
    2 => '²',
    3 => '³',
    4 => '⁴',
    5 => '⁵',
    6 => '⁶',
    _ => 'ⁿ',
  };

  static MathProblem _numberMc({
    required String typeId,
    required String stem,
    required int correct,
    required String explanation,
    String suffix = '',
    FunctionProblemExtras? functionExtras,
    GeometryDiagramExtras? geometryExtras,
  }) {
    final values = <int>[correct];
    for (final delta in [1, -1, 2, -2, 3, -3, 4, -4]) {
      if (values.length == 5) break;
      final value = correct + delta;
      if (!values.contains(value)) values.add(value);
    }
    return _mc(
      typeId: typeId,
      stem: stem,
      options: [for (final value in values) '${_fmt(value)}$suffix'],
      explanation: explanation,
      functionExtras: functionExtras,
      geometryExtras: geometryExtras,
    );
  }

  static MathProblem _mc({
    required String typeId,
    required String stem,
    required List<String> options,
    required String explanation,
    FunctionProblemExtras? functionExtras,
    GeometryDiagramExtras? geometryExtras,
  }) {
    assert(options.length == 5);
    return MathProblem(
      question:
          '$stem\n${[for (var i = 0; i < options.length; i++) '${i + 1}. ${options[i]}'].join('\n')}',
      answer: '1',
      explanation: explanation,
      multipleChoiceGridLayout: true,
      practiceTypeId: typeId,
      functionExtras: functionExtras,
      geometryExtras: geometryExtras,
    );
  }

  static int _nonZero(Random random, int min, int max) {
    int value;
    do {
      value = min + random.nextInt(max - min + 1);
    } while (value == 0);
    return value;
  }

  static String _fmt(int value) => value < 0 ? '−${value.abs()}' : '$value';

  static String _difference(String variable, int value) {
    if (value == 0) return variable;
    return value > 0 ? '$variable−$value' : '$variable+${value.abs()}';
  }

  static String _powerVariable(int power) => switch (power) {
    0 => '',
    1 => 'x',
    2 => 'x²',
    3 => 'x³',
    4 => 'x⁴',
    _ => 'x^{$power}',
  };

  static String _signedTerm(int coefficient, int power) {
    if (coefficient == 0) return '';
    final variable = _powerVariable(power);
    final magnitude = coefficient.abs();
    final body = power > 0 && magnitude == 1 ? variable : '$magnitude$variable';
    return coefficient < 0 ? '−$body' : '+$body';
  }

  static String _integerPolynomial(Map<int, int> coefficients) {
    final powers = coefficients.keys.toList()..sort((a, b) => b.compareTo(a));
    final buffer = StringBuffer();
    for (final power in powers) {
      final coefficient = coefficients[power] ?? 0;
      if (coefficient == 0) continue;
      final variable = _powerVariable(power);
      final magnitude = coefficient.abs();
      final body = power > 0 && magnitude == 1
          ? variable
          : '$magnitude$variable';
      if (buffer.isEmpty) {
        buffer.write(coefficient < 0 ? '−$body' : body);
      } else {
        buffer.write(coefficient < 0 ? '−$body' : '+$body');
      }
    }
    return buffer.isEmpty ? '0' : buffer.toString();
  }

  static Map<int, int> _differentiateIntegerPolynomial(
    Map<int, int> coefficients,
  ) => <int, int>{
    for (final entry in coefficients.entries)
      if (entry.key > 0) entry.key - 1: entry.value * entry.key,
  };

  static int _evaluateIntegerPolynomial(Map<int, int> coefficients, int x) {
    var value = 0;
    for (final entry in coefficients.entries) {
      value += entry.value * _intPow(x, entry.key);
    }
    return value;
  }

  static int _intPow(int base, int exponent) {
    var value = 1;
    for (var i = 0; i < exponent; i++) {
      value *= base;
    }
    return value;
  }

  static int _gcd(int a, int b) {
    var left = a.abs();
    var right = b.abs();
    while (right != 0) {
      final next = left % right;
      left = right;
      right = next;
    }
    return left == 0 ? 1 : left;
  }

  static String _fractionText(int numerator, int denominator) {
    if (numerator == 0) return '0';
    final divisor = _gcd(numerator, denominator);
    final n = numerator ~/ divisor;
    final d = denominator ~/ divisor;
    if (d == 1) return _fmt(n);
    return n < 0 ? '−(${n.abs()})/($d)' : '($n)/($d)';
  }

  static String _fractionCoefficient(
    int numerator,
    int denominator,
    int power,
  ) {
    final coefficient = _fractionText(numerator, denominator);
    if (power == 0) return coefficient;
    final variable = _powerVariable(power);
    if (coefficient == '1') return variable;
    if (coefficient == '−1') return '−$variable';
    return '$coefficient$variable';
  }

  static String _rationalPolynomial(List<List<int>> terms) {
    final buffer = StringBuffer();
    for (final term in terms) {
      final numerator = term[0];
      if (numerator == 0) continue;
      final denominator = term[1];
      final power = term[2];
      final absolute = _fractionCoefficient(
        numerator.abs(),
        denominator,
        power,
      );
      if (buffer.isEmpty) {
        buffer.write(numerator < 0 ? '−$absolute' : absolute);
      } else {
        buffer.write(numerator < 0 ? '−$absolute' : '+$absolute');
      }
    }
    return buffer.isEmpty ? '0' : buffer.toString();
  }

  static String _linearFactor(int root) {
    if (root == 0) return 'x';
    return root > 0 ? '(x−$root)' : '(x+${root.abs()})';
  }

  static String _signed(int value) {
    if (value == 0) return '';
    return value < 0 ? '−${value.abs()}' : '+$value';
  }

  static String _quadratic(int a, int b, int c) {
    final parts = <String>[];
    if (a != 0) {
      parts.add(
        a == 1
            ? 'x²'
            : a == -1
            ? '−x²'
            : '${_fmt(a)}x²',
      );
    }
    if (b != 0) {
      final term = b.abs() == 1 ? 'x' : '${b.abs()}x';
      parts.add(
        parts.isEmpty
            ? (b < 0 ? '−$term' : term)
            : (b < 0 ? '−$term' : '+$term'),
      );
    }
    if (c != 0 || parts.isEmpty) {
      parts.add(parts.isEmpty ? _fmt(c) : (c < 0 ? '−${c.abs()}' : '+$c'));
    }
    return parts.join();
  }

  static String _linear(int slope, int intercept) {
    final parts = <String>[];
    if (slope != 0) {
      parts.add(
        slope == 1
            ? 'x'
            : slope == -1
            ? '−x'
            : '${_fmt(slope)}x',
      );
    }
    if (intercept != 0 || parts.isEmpty) {
      parts.add(
        parts.isEmpty
            ? _fmt(intercept)
            : intercept < 0
            ? '−${intercept.abs()}'
            : '+$intercept',
      );
    }
    return parts.join();
  }
}
