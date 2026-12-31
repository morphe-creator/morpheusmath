/// 모과장 2026-12-27 승인 448유형 (고1 83 + 고2 56 + 고3 309). 기존 문항은행과 진도 키를 건드리지 않는다.
/// guide.txt의 # @approved-review JSON은 기존 두 단계 안내 파서와 호환되는 주석이며
/// 이 화면에서만 읽는다. C5, F4_2는 저장키 미확정으로 포함하지 않는다.
library;

import 'h1_approved_remaining_source.g.dart';
import 'h2_approved_explog_source.g.dart';
import 'h2_approved_trig_source.g.dart';
import 'h2_approved_seq_source.g.dart';
import 'h2_approved_limit_source.g.dart';
import 'h2_approved_diff_source.g.dart';
import 'h2_approved_integ_source.g.dart';
import 'h3_approved_seqlim_source.g.dart';
import 'h3_approved_diff2_source.g.dart';
import 'h3_approved_integ2_source.g.dart';
import 'h3_approved_prob_source.g.dart';
import 'h3_approved_stat_source.g.dart';
import 'h3_approved_conic_source.g.dart';
import 'h3_approved_vec_source.g.dart';
import 'h3_approved_space_source.g.dart';
import 'h3_approved_comb_source.g.dart';
import 'h1_remaining_review_figures.dart';

import 'dart:convert';
import 'package:morpheusmath/features/math_training/elementary/data/elem_two_pass_guides.g.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

class H1ApprovedReview {
  H1ApprovedReview(this.code, this.title, this.difficulty, this.screens);
  final String code, title, difficulty;
  final List<ElemScreen> screens;
}

const _prefix = '# @approved-review ';

/// Only presentation markup is normalized. The approved wording is preserved.
String _display(String value) => value
    .replaceAll('**', '')
    .replaceAll('`', '')
    .replaceAllMapped(RegExp(r'√(\([^()]+\)|[a-zA-Z0-9]+)'), (m) {
      final x = m.group(1)!;
      return '√{${x.startsWith('(') ? x.substring(1, x.length - 1) : x}}';
    });

/// Unsolved diagrams contain only givens or an empty structural scaffold.
/// Computed endpoints appear only on the later explanation page.
List<ElemFigure> _figures(String code, int step) {
  if (code == 'D1' && step == 3) {
    return const [
      ElemPlaneFigure(
        view: (-5, 6, -1, 10),
        grid: false,
        segs: [
          ElemPlaneSeg(-4, 9, -1, 3),
          ElemPlaneSeg(-1, 3, 2, 3),
          ElemPlaneSeg(2, 3, 5, 9),
          ElemPlaneSeg(-4, 7, 5, 7, style: ElemSegStyle.dash),
        ],
        caption: '풀이에서 확인한 거리의 합',
      ),
      ElemIneqLineFigure(min: -5, max: 6, from: -3, to: 4,
        fromClosed: true, toClosed: true, caption: '계산한 해 구간'),
    ];
  }
  if (code == 'C1' && step == 3) {
    // Generic graphs, not x² − 4x + k. No intersection coordinates or answer labels.
    return const [
      ElemPlaneFigure(grid: false, range: 3,
        parabolas: [ElemParabola(0.8, 0, -1)], caption: '두 점에서 만남'),
      ElemPlaneFigure(grid: false, range: 3,
        parabolas: [ElemParabola(0.8, 0, 0)], caption: '한 점에서 만남'),
      ElemPlaneFigure(grid: false, range: 3,
        parabolas: [ElemParabola(0.8, 0, 1)], caption: '만나지 않음'),
    ];
  }
  final remaining = h1RemainingReviewFigures(code, step);
  if (remaining.isNotEmpty) return remaining;
  if (step != 1) return const [];
  return switch (code) {
    'B1' || 'B3' => const [
      ElemTableFigure(['실수부분', '허수부분'], [['', '']], caption: '두 부분을 구분해요'),
    ],
    'B2' => const [
      ElemTableFigure(['순환 시작', ''], [['→', '↓'], ['↑', '←']], caption: '순환 구조'),
    ],
    'C1' => const [
      ElemTableFigure(['포물선과 x축'], [['두 점에서 만남'], ['한 점에서 만남'], ['만나지 않음']], caption: '위치 관계를 비교해요'),
    ],
    'C2' => const [
      ElemTableFigure(['α + β', 'αβ'], [['', '']], caption: '합과 곱'),
    ],
    'B5' => const [
      ElemTableFigure(['주어진 한 근', '다른 근', '합', '곱'], [['1 + 4i', '', '', '']], caption: '실수 계수'),
    ],
    'C3' => const [
      ElemOrderFlowFigure(layers: ['고차식', '차수 낮추기', '일차·이차식의 곱'], caption: '차수의 관계'),
    ],
    'C4' => const [
      ElemTableFigure(['일차식', '이차식'], [['x + y = 7', 'x² + y² = 25']], caption: '두 조건'),
    ],
    'D1' => const [
      ElemNumberLineFigure(min: -2, max: 3, marks: [-1, 2], caption: '기준점'),
    ],
    'F1' => const [
      ElemTableFigure(['첫 선택', '다음 선택'], [['상의', '하의']], caption: '선택의 관계'),
    ],
    'F2' => const [
      ElemTableFigure(['1번 자리', '2번 자리', '3번 자리'], [['', '', '']], caption: '빈 자리'),
    ],
    'F3' => const [
      ElemTableFigure(['대표', '대표'], [['', '']], caption: '역할 구분 없는 자리'),
    ],
    'F4' => const [
      ElemTableFigure(['묶음 틀', '나머지'], [['A · B', '']], caption: '묶음 구조'),
    ],
    _ => const [],
  };
}

Map<String, H1ApprovedReview> _readApproved() {
  final out = <String, H1ApprovedReview>{};
  for (final source in [elemTwoPassGuideSources['h1-equation'] ?? '', elemTwoPassGuideSources['h1-counting'] ?? '', h1ApprovedRemainingSource, h2ApprovedExplogSource, h2ApprovedTrigSource, h2ApprovedSeqSource, h2ApprovedLimitSource, h2ApprovedDiffSource, h2ApprovedIntegSource, h3ApprovedSeqlimSource, h3ApprovedDiff2Source, h3ApprovedInteg2Source, h3ApprovedProbSource, h3ApprovedStatSource, h3ApprovedConicSource, h3ApprovedVecSource, h3ApprovedSpaceSource, h3ApprovedCombSource]) {
    for (final line in source.split('\n')) {
      if (!line.startsWith(_prefix)) continue;
      final raw = jsonDecode(line.substring(_prefix.length)) as Map<String, dynamic>;
      final code = raw['code'] as String;
      if (out.containsKey(code)) throw StateError('Duplicate approved review: $code');
      final steps = raw['steps'] as List<dynamic>;
      if (steps.length != 6) throw StateError('Expected six steps: $code');
      final screens = <ElemScreen>[];
      for (var i = 0; i < steps.length; i++) {
        final s = steps[i] as Map<String, dynamic>;
        final choice = (s['choices'] as List<dynamic>? ?? const []).cast<String>();
        final answer = s['answer'] as String?;
        final question = s['question'] as String?;
        if (question != null && (choice.length < 2 || answer == null ||
            choice.where((c) => c == answer).length != 1)) {
          throw StateError('Incorrect approved question: $code step ${i + 1}');
        }
        final text = _display(s['text'] as String);
        screens.add(ElemScreen(
          title: '스텝 ${i + 1} · ${s['label']}',
          lines: [tea(text), if (question != null) coreBox(_display(question))],
          figures: _figures(code, i + 1),
          keyPoints: i == 2 && code == 'C1' ? const ['포물선과 x축의 위치 관계']
              : i == 2 && code == 'D1' ? const ['거리의 합'] : const [],
          check: question == null ? null : ElemCheck(
            choices: choice.map(_display).toList(growable: false),
            answerIndex: choice.indexOf(answer!),
            reveal: _display(answer),
          ),
        ));
      }
      out[code] = H1ApprovedReview(code, raw['title'] as String,
        raw['difficulty'] as String, List.unmodifiable(screens));
    }
  }
  if (out.length != 448) throw StateError('Expected 448 approved reviews; found ${out.length}');
  return Map.unmodifiable(out);
}

final Map<String, H1ApprovedReview> h1ApprovedReviews = _readApproved();

/// Exact mapping of approved lessons to existing stages. No synthetic stage IDs.
const h1ApprovedStageReviews = <String, List<String>>{
  '고1-방정식-01/compute': ['B1'],
  '고1-방정식-01/compute2': ['B3'],
  '고1-방정식-01/compute3': ['B2'],
  '고1-방정식-01/compute4': ['B2'],
  '고1-방정식-02/compute': ['C1'],
  '고1-방정식-02/compute2': ['C1'],
  '고1-방정식-03/compute': ['C2'],
  '고1-방정식-03/compute3': ['B5'],
  '고1-방정식-05/compute': ['C3'],
  '고1-방정식-05/compute3': ['C4'],
  '고1-방정식-06/compute2': ['D1'],
  '고1-경우-01/compute': ['F1'],
  '고1-경우-02/compute': ['F2', 'F4'],
  '고1-경우-02/compute2': ['F2'],
  '고1-경우-02/compute3': ['F2'],
  '고1-경우-03/compute': ['F3'],
  '고1-방정식-06/compute3': ['D2', 'D5'],
  '고1-방정식-06/compute4': ['D3'],
  '고1-명제-05/compute': ['D4'],
  '고1-방정식-04/compute3': ['E2', 'E2_2'],
  '고1-방정식-04/compute2': ['E3'],
  '고1-절댓값-02/compute': ['BV3'],
  '고3-경우-01/compute': ['BZ1', 'BZ2', 'BZ3', 'BZ4', 'BZ5'],
  '고3-경우-01/compute2': ['CA1', 'CA2', 'CA3', 'CA4', 'CA5'],
  '고3-경우-02/compute': ['CB1', 'CB2', 'CB3', 'CB4', 'CB5'],
  '고3-경우-02/compute2': ['CC1', 'CC2', 'CC3', 'CC4', 'CC5'],
  '고3-경우-03/compute': ['CD1', 'CD2', 'CD3', 'CD4', 'CD5'],
  '고3-경우-03/compute2': ['CE1', 'CE2', 'CE3', 'CE4', 'CE5'],
  '고3-경우-04/compute': ['CF1', 'CF2', 'CF3', 'CF4', 'CF5'],
  '고3-경우-04/compute2': ['CG1', 'CG2', 'CG3', 'CG4', 'CG5'],
  '고3-경우-05/compute': ['CH1', 'CH2', 'CH3', 'CH4', 'CH5'],
  '고3-경우-05/compute2': ['CI1', 'CI2', 'CI3', 'CI4', 'CI5'],
  '고1-행렬-01/compute': ['G1'],
  '고1-행렬-01/compute2': ['G1'],
  '고1-행렬-02/compute5': ['G2'],
  '고1-행렬-02/compute6': ['G3'],
  '고1-직선-04/compute': ['H2'],
  '고1-직선-05/compute': ['H3'],
  '고1-원-01/compute': ['CN1', 'CN2', 'CN3', 'CN4'],
  '고1-원-01/compute2': ['CJ2', 'CP1', 'CP2', 'CP3'],
  '고1-원-02/compute': ['H4', 'CP4', 'CP5', 'CQ1'],
  '고1-원-02/compute2': ['CQ2', 'CQ3', 'CQ4', 'CQ5'],
  '고1-원-03/compute': ['CR1', 'CR2', 'CR3', 'CR4'],
  '고1-원-03/compute2': ['CR5', 'CS1', 'CS2', 'CS3'],
  '고1-원-04/compute': ['CT2', 'CT1', 'CV1', 'CV2'],
  '고1-원-04/compute2': ['CU2', 'CU1', 'CV3', 'CV4'],
  '고1-원-05/compute2': ['CT3', 'CT4'],
  '고1-원-05/compute': ['CJ5'],
  '고1-이동-02/compute': ['H7'],
  '고1-직선-01/compute2': ['H8'],
  '고1-직선-05/compute2': ['H9'],
  '고1-집합-03/compute': ['I1'],
  '고1-집합-02/compute': ['I2'],
  '고1-명제-03/compute': ['I3'],
  '고1-명제-04/compute2': ['I4'],
  '고1-명제-04/compute': ['I5'],
  '고1-함수-10/compute': ['J2', 'J2_2'],
  '고1-함수-10/compute2': ['J2'],
  '고1-함수-15/compute': ['J3', 'J3_2'],
  '고1-함수-01/compute2': ['J4'],
  '고2-지수로-01/compute': ['K1'],
  '고2-지수로-05/compute': ['K3'],
  '고2-지수로-02/compute': ['K4'],
  '고2-삼각-01/compute': ['L1'],
  '고2-삼각-02/compute': ['L2'],
  '고2-삼각-07/compute': ['L3'],
  '고2-삼각-10/compute': ['L4'],
  '고2-삼각-04/compute': ['L5'],
  '고2-삼각-08/compute': ['L6'],
  '고2-삼각-09/compute': ['L7'],
  '고2-삼각-05/compute': ['L8'],
  '고2-수열-01/compute': ['M1'],
  '고2-수열-02/compute': ['M2'],
  '고2-수열-03/compute': ['M3'],
  '고2-수열-04/compute': ['M4'],
  '고2-수열-05/compute': ['M5', 'M5_2'],
  '고2-극한-01/compute': ['N1'],
  '고2-극한-02/compute': ['N2A'],
  '고2-극한-02/compute2': ['N2B', 'N2B_2'],
  '고2-극한-03/compute': ['N3'],
  '고2-극한-04/compute': ['N4', 'N4_2'],
  '고2-극한-05/compute': ['N5'],
  '고2-삼각-06/compute': ['L9'],
  '고2-미분-01/compute': ['O1'],
  '고2-미분-02/compute': ['O2'],
  '고2-미분-03/compute': ['O3'],
  '고2-미분-04/compute': ['O4'],
  '고2-미분-05/compute': ['O5'],
  '고2-적분-01/compute': ['P1'],
  '고2-적분-02/compute': ['P2'],
  '고2-적분-03/compute': ['P3'],
  '고2-적분-04/compute': ['P4'],
  '고2-적분-05/compute': ['P5'],
  '고2-극한-03/compute2': ['Q1'],
  '고2-극한-04/compute2': ['Q2'],
  '고2-극한-05/compute2': ['Q3'],
  '고2-미분-03/compute2': ['Q4'],
  '고2-삼각-06/compute2': ['Q5', 'Q5_2'],
  '고2-적분-06/compute': ['R1'],
  '고3-수열극한-01/compute': ['R2'],
  '고3-수열극한-02/compute': ['R3'],
  '고3-수열극한-03/compute': ['R4'],
  '고3-수열극한-04/compute': ['R5'],
  '고2-극한-01/compute2': ['S1'],
  '고2-미분-01/compute2': ['S2'],
  '고2-미분-02/compute2': ['S3'],
  '고2-미분-04/compute2': ['S4'],
  '고2-미분-05/compute2': ['S5'],
  '고2-적분-01/compute2': ['T1'],
  '고2-적분-02/compute2': ['T2'],
  '고2-적분-03/compute2': ['T3'],
  '고2-적분-04/compute2': ['T4', 'T4_2'],
  '고2-적분-05/compute2': ['T5'],
  '고3-수열극한-01/compute2': ['U1'],
  '고3-수열극한-02/compute2': ['U2'],
  '고3-수열극한-03/compute2': ['U3'],
  '고3-수열극한-04/compute2': ['U4', 'U4_2'],
  '고3-수열극한-응용/twostep': ['U5'],
  '고3-미분법-01/compute': ['V1'],
  '고3-미분법-02/compute': ['V2'],
  '고3-미분법-03/compute': ['V3'],
  '고3-미분법-04/compute': ['V4'],
  '고3-미분법-05/compute': ['V5'],
  '고3-미분법-01/compute2': ['W1'],
  '고3-미분법-02/compute2': ['W2'],
  '고3-미분법-03/compute2': ['W3'],
  '고3-미분법-04/compute2': ['W4'],
  '고3-미분법-05/compute2': ['W5', 'W5_2', 'W5_3'],
  '고3-미분법-응용/blank': ['X1'],
  '고3-미분법-응용/reverse': ['X2'],
  '고3-미분법-응용/mix': ['X3'],
  '고3-미분법-응용/twostep': ['X4'],
  '고3-미분법-응용/speed': ['X5'],
  '고3-적분법-01/compute': ['Z1'],
  '고3-적분법-02/compute': ['Z2', 'Z3'],
  '고3-적분법-03/compute': ['Z4'],
  '고3-적분법-04/compute': ['Z5'],
  '고3-적분법-01/compute2': ['AA1'],
  '고3-적분법-02/compute2': ['AA2', 'AA3', 'AA3_2'],
  '고3-적분법-03/compute2': ['AA4'],
  '고3-적분법-04/compute2': ['AA5'],
  '고3-적분법-응용/blank': ['AB1'],
  '고3-적분법-응용/reverse': ['AB2'],
  '고3-적분법-응용/mix': ['AB3'],
  '고3-적분법-응용/twostep': ['AB4'],
  '고3-적분법-응용/speed': ['AB5'],
  '고3-확률-01/compute': ['AC1', 'AC2', 'AC4'],
  '고3-확률-01/compute2': ['AD1', 'AD2', 'AD3', 'AD4'],
  '고3-확률-02/compute': ['AE1', 'AE2', 'AE3', 'AE4'],
  '고3-확률-02/compute2': ['AF2', 'AF3', 'AF5'],
  '고3-확률-03/compute': ['AG1', 'AG2', 'AG3', 'AG4', 'AG5'],
  '고3-확률-03/compute2': ['AH1', 'AH3'],
  '고3-확률-04/compute': ['AI1', 'AI2', 'AI3', 'AI4'],
  '고3-확률-04/compute2': ['AJ1', 'AJ2', 'AJ3'],
  '고3-확률-05/compute': ['AK1', 'AK2', 'AK3', 'AK4'],
  '고3-확률-05/compute2': ['AL1', 'AL2', 'AL3', 'AL4'],
  '고3-통계-01/compute': ['AM1', 'AM2', 'AM3', 'AM4', 'AM5'],
  '고3-통계-01/compute2': ['AN1', 'AN2', 'AN3', 'AN4', 'AN5'],
  '고3-통계-02/compute': ['AO1', 'AO2', 'AO3', 'AO4', 'AO5'],
  '고3-통계-02/compute2': ['AP1', 'AP2', 'AP3', 'AP4', 'AP5'],
  '고3-통계-03/compute': ['AQ1', 'AQ2', 'AQ3', 'AQ4', 'AQ5'],
  '고3-통계-03/compute2': ['AR1', 'AR2', 'AR3', 'AR4', 'AR5'],
  '고3-통계-04/compute': ['AS1', 'AS2', 'AS3', 'AS4', 'AS5'],
  '고3-통계-04/compute2': ['AT1', 'AT2', 'AT3', 'AT4', 'AT5'],
  '고3-통계-05/compute': ['AU1', 'AU2', 'AU3', 'AU4', 'AU5'],
  '고3-통계-05/compute2': ['AV1', 'AV2', 'AV3', 'AV4', 'AV5'],
  '고3-이차곡선-01/compute': ['AX1', 'AX2', 'AX3', 'AX4', 'AX5'],
  '고3-이차곡선-01/compute2': ['AY1','AY2','AY3','AY4','AY5'],
  '고3-이차곡선-02/compute': ['AZ1','AZ2','AZ3','AZ4','AZ5'],
  '고3-이차곡선-02/compute2': ['BA1','BA2','BA3','BA4','BA5'],
  '고3-이차곡선-03/compute': ['BB1','BB2','BB3','BB4','BB5'],
  '고3-이차곡선-03/compute2': ['BC1','BC2','BC3','BC4','BC5'],
  '고3-이차곡선-04/compute': ['BD1','BD2','BD3','BD4','BD5'],
  '고3-이차곡선-04/compute2': ['BE1','BE2','BE3','BE4','BE5'],
  '고3-벡터-01/compute': ['BF1','BF2','BF3','BF4','BF5'],
  '고3-벡터-01/compute2': ['BG1','BG2','BG3','BG4','BG5'],
  '고3-벡터-02/compute': ['BH1','BH2','BH3','BH4','BH5'],
  '고3-벡터-02/compute2': ['BI1','BI2','BI3','BI4','BI5'],
  '고3-벡터-03/compute': ['BJ1','BJ2','BJ3','BJ4','BJ5'],
  '고3-벡터-03/compute2': ['BK1','BK2','BK3','BK4','BK5'],
  '고3-벡터-04/compute': ['BL1','BL2','BL3','BL4','BL5'],
  '고3-벡터-04/compute2': ['BM1','BM2','BM3','BM4','BM5'],
  '고3-공간-01/compute': ['BN1','BN2','BN3','BN4','BN5'],
  '고3-공간-01/compute2': ['BO1','BO2','BO3','BO4','BO5'],
  '고3-공간-02/compute': ['BP1','BP2','BP3','BP4','BP5'],
  '고3-공간-02/compute2': ['BQ1','BQ2','BQ3','BQ4','BQ5'],
  '고3-공간-03/compute': ['BR1','BR2','BR3','BR4','BR5'],
  '고3-공간-03/compute2': ['BS1','BS2','BS3','BS4','BS5'],
  '고3-공간-04/compute': ['BT1','BT2','BT3','BT4','BT5'],
  '고3-공간-04/compute2': ['BU1','BU2','BU3','BU4','BU5'],
  '고3-공간-05/compute': ['CL1', 'CL2', 'CL3', 'CL4', 'CL5'],
  '고3-공간-05/compute2': ['CL5', 'CM1', 'CM2', 'CM3', 'CM4', 'CM5'],
  '고1-함수-02/compute2': ['DA5'],
  '고1-절댓값-02/compute2': ['BV3_2'],
  '고1-함수-03/compute2': ['DD2'],
  '고1-함수-15/compute2': ['DD4'],
  '고2-수열-01/compute2': ['CY1'],
  '고2-수열-02/compute2': ['CY2'],
  '고1-다항식-02/compute2': ['DC1'],
  '고1-다항식-04/compute': ['DC2'],
  '고1-다항식-04/compute4': ['DC3'],
  '고1-다항식-04/compute3': ['DC4'],
  '고1-다항식-04/compute8': ['DC5'],
};

List<H1ApprovedReview> h1ReviewsForStage(String stageId) =>
  [for (final code in h1ApprovedStageReviews[stageId] ?? const <String>[])
    h1ApprovedReviews[code]!];

/// PRM-2/3 are introductory coverage only. Preserve their existing
/// type-specific guidance; other approved direct routes bypass duplicate guide entry.
bool h1SkipLegacyGuidance(String stageId) => h1ApprovedStageReviews.containsKey(stageId)
    && stageId != '고1-경우-02/compute2' && stageId != '고1-경우-02/compute3';
