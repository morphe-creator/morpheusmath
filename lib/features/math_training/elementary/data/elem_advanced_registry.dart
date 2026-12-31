/// 대단원별 심화 사다리(Lv 2~4) · 대단원 평가 등록부.
///
/// 새 대단원에 심화를 붙일 때:
/// 1. `data/advanced/<단원>_advanced.dart`에 Lv 2·3·4 생성기([ElemAdvancedGen])를 만든다.
/// 2. `data/advanced/<단원>_guides.dart`에 레벨별 호롱이 풀이 요령(개념정리) 원고를 둔다.
/// 3. 둘을 묶은 [ElemAdvancedLadder](대단원 id · 저장 기준 소단원 id)를 아래 목록에 한 줄 추가한다.
/// 코스 맵 그 대단원 줄 오른쪽에 `[응용] → [심화] → [최상위] → [대단원 평가]` 노드가 자동으로 붙는다.
/// 기존 소단원 단계 id · 진도 키는 그대로이고, 심화 기록만 `<기준 트리id>/adv<레벨>` ·
/// `<기준 트리id>/exam-<난이도>` 키로 새로 쌓인다.
library;
import 'advanced/h1_counting_advanced.dart';


import 'package:morpheusmath/features/math_training/elementary/data/advanced/g5_area_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g5_avg_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g5_cuboid_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g5_decmul_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g5_fracmul_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g5_round_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g5_sym_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g5_corr_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g5_factor_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g5_fracadd_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g5_mix_order_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g5_reduce_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g6_decdiv1_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g6_fracdiv1_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g6_graph_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g6_prism_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g6_ratio_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g6_volume_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g6_circle_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g6_decdiv2_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g6_fracdiv2_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g6_proportion_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g6_round_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g6_space_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_fn_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_absfn_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_circle_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_line_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high1_movement.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_equation_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_polynomial_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_remainder_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_prop_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h1_set_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h2_absfn_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h2_diff_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h2_explog_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h2_trig_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h2_seq_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h2_integ_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_comb_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_prob_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_stat_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_space_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_vec_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_conic_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_seqlim_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_diff2_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_integ2_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h2_limit_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m1_coord_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m1_construct_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m1_equation_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m1_geo_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m1_integer_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m1_letter_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m1_plane_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m1_prime_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m1_stat_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_expr_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_fneq_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_ineq_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_linfn_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_prob_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_pyth_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_quad_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_rational_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_similar_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_system_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_triangle_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m3_circle_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m3_factor_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m3_quadeq_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m3_quadfn_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m3_quadrel_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m3_radical_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m3_root_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m3_stat_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m3_trig_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_ai_intro_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_ai_data_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_ai_pred_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_ai_opt_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

abstract final class ElemAdvancedRegistry {
  static final List<ElemAdvancedLadder> _ladders = [
    // 초5 1학기
    g5MixOrderLadder,
    g5FactorLadder,
    g5CorrLadder,
    g5ReduceLadder,
    g5FracAddLadder,
    g5AreaLadder,
    // 초5 2학기
    g5RoundLadder,
    g5FracMulLadder,
    g5SymLadder,
    g5DecMulLadder,
    g5CuboidLadder,
    g5AvgLadder,
    // 초6 1학기
    g6FracDiv1Ladder,
    g6PrismLadder,
    g6DecDiv1Ladder,
    g6RatioLadder,
    g6GraphLadder,
    g6VolumeLadder,
    // 초6 2학기
    g6FracDiv2Ladder,
    g6SpaceLadder,
    g6DecDiv2Ladder,
    g6ProportionLadder,
    g6CircleLadder,
    g6RoundLadder,
  ];

  /// 고등 사다리(고1 2학기 집합 …). [all](초등 등록 수 검사용)과 따로 두고, 찾기([forUnit] · [forTree])에는 함께 쓴다.
  static final List<ElemAdvancedLadder> _highLadders = [
    // 고1 2학기
    h1SetLadder,
    h1PropLadder,
    h1FnLadder,
    h1AbsFnLadder,
    h1CountingLadder,
    h1LineLadder,
    h1MovementLadder,
    h1PolynomialLadder,
    h1EquationLadder,
    h1RemainderLadder,
    h1CircleLadder,
    // 고2 1학기
    h2ExpLogLadder,
    h2TrigLadder,
    h2SeqLadder,
    // 고2 2학기
    h2LimitLadder,
    h2DiffLadder,
    h2IntegLadder,
    h2AbsFnLadder,
    // 고3 1학기(확률과 통계)
    h3CombLadder,
    h3ProbLadder,
    h3StatLadder,
    // 고3(기하) 이차곡선 · 평면벡터 · 공간도형과 공간좌표
    h3ConicLadder,
    h3VecLadder,
    h3SpaceLadder,
    // 고3 미적분Ⅱ
    h3SeqLimLadder,
    h3Diff2Ladder,
    h3Integ2Ladder,
    // 고3 인공지능 수학
    h3AiIntroLadder,
    h3AiDataLadder,
    h3AiPredLadder,
    h3AiOptLadder,
  ];

  /// 중등 사다리(중1 · 중2 · 중3). [all](초등 등록 수 검사용)과 따로 두고, 찾기([forUnit] · [forTree])에는 함께 쓴다.
  static final List<ElemAdvancedLadder> _midLadders = [
    // 중1
    m1PrimeLadder,
    m1IntegerLadder,
    m1LetterLadder,
    m1EquationLadder,
    m1CoordLadder,
    m1GeoLadder,
    m1ConstructLadder,
    m1PlaneLadder,
    m1StatLadder,
    // 중2
    m2RationalLadder,
    m2ExprLadder,
    m2IneqLadder,
    m2SystemLadder,
    m2LinfnLadder,
    m2FneqLadder,
    m2TriangleLadder,
    m2QuadLadder,
    m2SimilarLadder,
    m2PythLadder,
    m2ProbLadder,
    // 중3
    m3RootLadder,
    m3RadicalLadder,
    m3FactorLadder,
    m3QuadeqLadder,
    m3QuadfnLadder,
    m3QuadrelLadder,
    m3TrigLadder,
    m3CircleLadder,
    m3StatLadder,
  ];

  static Iterable<ElemAdvancedLadder> get _everything => [..._ladders, ..._highLadders, ..._midLadders];

  /// 대단원 [unitId]의 심화 사다리(없으면 null).
  static ElemAdvancedLadder? forUnit(String unitId) {
    for (final l in _everything) {
      if (l.unitId == unitId) return l;
    }
    return null;
  }

  /// 저장 기준 소단원 [treeId]의 심화 사다리(없으면 null).
  static ElemAdvancedLadder? forTree(String treeId) {
    for (final l in _everything) {
      if (l.treeId == treeId) return l;
    }
    return null;
  }

  static bool hasUnit(String unitId) => forUnit(unitId) != null;

  /// 초등 사다리(초5 · 초6).
  static Iterable<ElemAdvancedLadder> get all => _ladders;

  /// 고등 사다리(고1 …).
  static Iterable<ElemAdvancedLadder> get high => _highLadders;

  /// 중등 사다리(중1 · 중2 · 중3).
  static Iterable<ElemAdvancedLadder> get mid => _midLadders;
}
