/// 수학 소단원 개념 OX 중앙 등록부.
///
/// 새 단원을 추가할 때는 `data/ox/<단원>_ox.dart`에 `Map<String, List<ElemConceptOxItem>>`을 만들고
/// 아래 [_banks]에 전개(`...`)만 추가한다.
library;

import 'package:morpheusmath/features/math_training/elementary/data/ox/e6_concept_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/e5_concept_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/e4_concept_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/e3_concept_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/e2_concept_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/e1_concept_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/m3_concept_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/m2_concept_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/m1_concept_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/h1_absfn_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/h1_fn_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/h1_prop_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/h1_set_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/h1_move_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/h1_circle_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/h1_line_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/h1_remainder_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/h1_matrix_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/h1_count_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/h1_eq_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/h1_poly_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/h2_absfn_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/h2_diff_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/h2_explog_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/h2_integ_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/h2_limit_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/h2_seq_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/h2_trig_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/h3_comb_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/h3_prob_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/h3_stat_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/h3_seqlim_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/h3_diff2_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/h3_integ2_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/h3_conic_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/h3_vec_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/h3_space_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/h3_ai_intro_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/h3_ai_data_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/h3_ai_pred_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/data/ox/h3_ai_opt_ox.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_ox.dart';

abstract final class ElemConceptOxBank {
  static final Map<String, List<ElemConceptOxItem>> _banks = {
    ...e6ConceptOxBanks,
    ...e5ConceptOxBanks,
    ...e4ConceptOxBanks,
    ...e3ConceptOxBanks,
    ...e2ConceptOxBanks,
    ...e1ConceptOxBanks,
    ...m3ConceptOxBanks,
    ...m2ConceptOxBanks,
    ...m1ConceptOxBanks,
    ...h1AbsFnOxBanks,
    ...h1FnOxBanks,
    ...h1PropOxBanks,
    ...h1SetOxBanks,
    ...h1MoveOxBanks,
    ...h1CircleOxBanks,
    ...h1LineOxBanks,
    ...h1RemainderOxBanks,
    ...h1MatrixOxBanks,
    ...h1CountOxBanks,
    ...h1EqOxBanks,
    ...h1PolyOxBanks,
    ...h2SeqOxBanks,
    ...h2LimitOxBanks,
    ...h2DiffOxBanks,
    ...h2IntegOxBanks,
    ...h2AbsFnOxBanks,
    ...h2ExpLogOxBanks,
    ...h2TrigOxBanks,
    ...h3CombOxBanks,
    ...h3ProbOxBanks,
    ...h3StatOxBanks,
    ...h3SeqLimOxBanks,
    ...h3Diff2OxBanks,
    ...h3Integ2OxBanks,
    ...h3ConicOxBanks,
    ...h3VecOxBanks,
    ...h3SpaceOxBanks,
    ...h3AiIntroOxBanks,
    ...h3AiDataOxBanks,
    ...h3AiPredOxBanks,
    ...h3AiOptOxBanks,
  };

  static List<ElemConceptOxItem> of(String treeId) =>
      _banks[treeId] ?? const [];

  static bool exists(String treeId) => of(treeId).isNotEmpty;

  static Iterable<String> get registeredTreeIds => _banks.keys;
}
