import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';

/// 고등 해석기하(거리 → 원·직선·두 원·이동·접선 길이) 개념 페이지.
/// 좌 요점 / 우 교과서 설명. 중등 일차·점선면과 같은 밀도.
class HighAnalyticGeometryTheory {
  HighAnalyticGeometryTheory._();

  static String d(String left, String right, [String? diagram]) {
    final r = (diagram == null || diagram.isEmpty)
        ? right
        : '${right.trim()}\n\n__DIAGRAM:${diagram}__';
    return DualPaneText.encode(left, r);
  }

  /// 개념 DualPane 오른쪽 도형 탭용 extras.
  static GeometryDiagramExtras? extrasFor(String marker) {
    final id = marker.replaceAll('__DIAGRAM:', '').replaceAll('__', '');
    return switch (id) {
      'hgeo22_numberline' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.numberLineDistance,
        labels: ['-7', '4'],
      ),
      'hgeo23_plane' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.coordinateDivision,
        labels: ['distance', 'AB', '수평 · d=7'],
        markedSides: ['1', '8', '-6', '8', '', '', '', ''],
      ),
      'hgeo23_triple' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.coordinateDivision,
        labels: ['distance', 'AB', '3-4-5 · d=5'],
        markedSides: ['0', '0', '3', '4', '', '', '', ''],
      ),
      'hgeo24_locus' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.circleLineRelation,
        labels: ['locus', '자취(점선 원) ∩ x=4  ·  (4, ±8)'],
        markedSides: ['-2', '0', '10', '1', '0', '-4'],
      ),
      'hgeo24_vline' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.coordinateDivision,
        labels: ['locus_v', 'B', '자취 x=4  ·  B(4, k)'],
        markedSides: ['4', '4', '8', '4', '-8'],
      ),
      'hgeo25_equal' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.coordinateDivision,
        labels: ['distance', 'P', 'x축 등거리 P(1, 0)'],
        markedSides: ['-2', '1', '2', '3', '', '', '1', '0'],
      ),
      'hgeo25_yaxis' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.coordinateDivision,
        labels: ['distance', 'P', 'y축 등거리 P(0, 4)'],
        markedSides: ['4', '2', '-2', '8', '', '', '0', '4'],
      ),
      'hgeo25_bisector' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.coordinateDivision,
        labels: ['perp_bisector', 'P', '자취: AB의 수직이등분선'],
        markedSides: ['-2', '1', '2', '3', '', '', '1', '0'],
      ),
      'hgeo26_reflect' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.coordinateDivision,
        labels: ['reflect', 'P', '거울 · AB′ ∩ x축'],
        markedSides: ['0', '2', '8', '4', '', '', '8/3', '0'],
      ),
      'hgeo27_sqsum' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.coordinateDivision,
        labels: ['distance', 'P', '제곱합 최소 P(3, 0)'],
        markedSides: ['0', '2', '6', '4', '', '', '3', '0'],
      ),
      'hgeo32_mid' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.coordinateDivision,
        labels: ['midpoint', 'M', '중점 M(0, 5)'],
        markedSides: ['-4', '2', '4', '8', '', '', '0', '5'],
      ),
      'hgeo66_numberline' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.numberLineInternalDivision,
        labels: ['internal', 'P', 'AP:PB = 1:2'],
        markedSides: ['2', '8', '1', '2', '4', '1', '9'],
      ),
      'hgeo28_internal' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.coordinateDivision,
        labels: ['internal', 'P', '1:2 → P(4, 6)'],
        markedSides: ['2', '4', '8', '10', '1', '2', '4', '6'],
      ),
      'hgeo29_internal' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.coordinateDivision,
        labels: ['internal', 'P', '1:2 · k=7 → P(4, 8)'],
        markedSides: ['2', '7', '8', '10', '1', '2', '4', '8'],
      ),
      'hgeo30_external' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.coordinateDivision,
        labels: ['external', 'P', '3:1 외분 → P(10, 11)'],
        markedSides: ['1', '2', '7', '8', '3', '1', '10', '11'],
      ),
      'hgeo31_external' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.coordinateDivision,
        labels: ['external', 'P', '3:1 · k=8 → P(11, 2)'],
        markedSides: ['2', '8', '8', '4', '3', '1', '11', '2'],
      ),
      'hgeo34_centroid' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.coordinateDivision,
        labels: ['centroid', 'G', '중선 2:1 · G(2, 3)'],
        markedSides: ['0', '0', '6', '0', '0', '9', '2', '3'],
      ),
      'hgeo34_median' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.coordinateDivision,
        labels: ['centroid', 'G', '중선 2:1'],
        markedSides: ['0', '0', '6', '0', '0', '6', '2', '2'],
      ),
      'hgeo38_median' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.centroidMedian,
        labels: ['pappus', 'M = BC의 중점'],
        markedSides: ['AB', 'AC', 'BM', 'AM'],
      ),
      'hgeo38_formula' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.centroidMedian,
        labels: ['pappus', 'BM = CM = a/2'],
        markedSides: ['c', 'b', 'a/2', 'm'],
      ),
      'hgeo38_right' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.centroidMedian,
        labels: ['pappus', 'right', '빗변 중선 = 빗변/2'],
        markedSides: ['c', 'b', 'a/2', 'm=c/2'],
      ),
      'hgeo71_area' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.coordinateDivision,
        labels: ['area', 'S', '밑변 6 · 높이 8 · S=24'],
        markedSides: ['0', '0', '6', '0', '0', '8', '', ''],
      ),
      'hgeo71_frac' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.coordinateDivision,
        labels: ['area', 'S', 'S=3/2'],
        markedSides: ['0', '0', '3', '0', '0', '1', '', ''],
      ),
      'hgeo71_zero' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.coordinateDivision,
        labels: ['area', 'S', '한 직선 · S=0'],
        markedSides: ['0', '0', '2', '2', '4', '4', '', ''],
      ),
      'hgeo55_eq' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.perpendicularLines,
        labels: ['eq', '점 (2,−1), m=−1/2'],
        markedSides: ['-1/2', '0', '2', '-1', '-1/2', '0'],
      ),
      'hgeo55_horiz' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.perpendicularLines,
        labels: ['eq', '수평선 y=5'],
        markedSides: ['0', '5', '3', '5', '0', '5'],
      ),
      'hgeo55_vert' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.coordinateDivision,
        labels: ['locus_v', 'P', '수직선 x=3  ·  (3, 5)'],
        markedSides: ['3', '3', '5'],
      ),
      'hgeo56_two' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.perpendicularLines,
        labels: ['eq', 'A(1,2), B(3,6) → y=2x'],
        markedSides: ['2', '0', '1', '2', '2', '0'],
      ),
      'hgeo56_vert' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.coordinateDivision,
        labels: ['locus_v', 'P', '수직선 x=2'],
        markedSides: ['2', '2', '5', '2', '-1'],
      ),
      'hgeo57_same' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.perpendicularLines,
        labels: ['eq', '2x−y+4=0  =  y=2x+4'],
        markedSides: ['2', '4', '0', '4', '2', '4'],
      ),
      'hgeo36_perp' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.perpendicularLines,
        labels: ['slope', 'm=2  ⊥  m=−1/2'],
        markedSides: ['2', '1', '', '', '-1/2', '0'],
      ),
      'hgeo36_hv' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.coordinateDivision,
        labels: ['locus_v', 'P', 'y=3  ⊥  x=−1'],
        markedSides: ['-1', '-1', '3'],
      ),
      'hgeo37_eq' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.perpendicularLines,
        labels: ['eq', 'ℓ: y=2x+1  ·  P(4,3)  ·  수직'],
        markedSides: ['2', '1', '4', '3', '-1/2', '5'],
      ),
      'hgeo37_hv' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.coordinateDivision,
        labels: ['locus_v', 'P', 'y=3 ⊥ 수직선 x=4'],
        markedSides: ['4', '4', '-1'],
      ),
      'hgeo58_cross' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.perpendicularLines,
        labels: ['eq', '교점 (2, 5)'],
        markedSides: ['2', '1', '2', '5', '-1', '7'],
      ),
      'hgeo58_para' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.perpendicularLines,
        labels: ['eq', '평행 · 교점 없음'],
        markedSides: ['2', '1', '', '', '2', '-3'],
      ),
      'hgeo59_para' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.perpendicularLines,
        labels: ['eq', '평행 · 점 (0,4)'],
        markedSides: ['2', '1', '0', '4', '2', '4'],
      ),
      'hgeo59_perp' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.perpendicularLines,
        labels: ['eq', '수직 · 점 (0,4)'],
        markedSides: ['2', '1', '0', '4', '-1/2', '4'],
      ),
      'hgeo39_dist' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.pointLineDistance,
        labels: ['general', '3x+4y−10=0, P(1,1), d=3/5'],
        markedSides: ['3', '4', '-10', '1', '1'],
      ),
      'hgeo39_far' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.pointLineDistance,
        labels: ['general', 'ℓ: y=−2  ·  P(1,4)  ·  d=6'],
        markedSides: ['0', '1', '2', '1', '4'],
      ),
      'hgeo40_std' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.circleEquation,
        labels: ['standard', '(x−2)²+(y+1)²=9  ·  C(2,−1), r=3'],
        markedSides: ['2', '-1', '3'],
      ),
      'hgeo41_write' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.circleEquation,
        labels: ['standard', 'C(1,−2), r=5  ·  (x−1)²+(y+2)²=25'],
        markedSides: ['1', '-2', '5'],
      ),
      'hgeo41_origin' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.circleEquation,
        labels: ['origin', 'C(3,4) · 원점 통과 · r=5'],
        markedSides: ['3', '4', '5'],
      ),
      'hgeo42_exp' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.circleEquation,
        labels: ['expanded', '(x−2)²+(y+3)²=16'],
        markedSides: ['2', '-3', '4'],
      ),
      'hgeo43_k' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.circleEquation,
        labels: ['condition', '동심원 · r²=13−k'],
        markedSides: ['3', '-2', '3'],
      ),
      'hgeo44_touch' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.circleLineRelation,
        labels: ['one', 'd=r=5  ·  접함'],
        markedSides: ['0', '0', '5', '3', '4', '-25'],
      ),
      'hgeo44_two' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.circleLineRelation,
        labels: ['two', 'd=3 < r=5  ·  두 점'],
        markedSides: ['0', '0', '5', '3', '4', '-15'],
      ),
      'hgeo45_axis' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.circleLineRelation,
        labels: ['two', 'y=0  ·  (5,0),(−5,0)'],
        markedSides: ['0', '0', '5', '0', '1', '0'],
      ),
      'hgeo45_touch' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.circleLineRelation,
        labels: ['one', 'x=3  ·  접점 (3,0)'],
        markedSides: ['1', '0', '4', '1', '0', '-3'],
      ),
      'hgeo49_on' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.circleLineRelation,
        labels: ['one', '원 위 (3,4) · 3x+4y=25'],
        markedSides: ['0', '0', '5', '3', '4', '-25'],
      ),
      'hgeo49_m' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.circleLineRelation,
        labels: ['one', 'y=x+2 · m=1'],
        markedSides: ['0', '0', '1.414', '1', '-1', '2'],
      ),
      'hgeo49_off' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.circleLineRelation,
        labels: ['one', 'C(1,2) 위 (4,6) · 3x+4y=36'],
        markedSides: ['1', '2', '5', '3', '4', '-36'],
      ),
      'hgeo72_len' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.circleEquation,
        labels: ['standard', 'P(0,13) · PT=12'],
        markedSides: ['0', '0', '5'],
      ),
      'hgeo46_ext' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.twoCircles,
        labels: ['ext', 'δ=5=3+2 외접'],
        markedSides: ['0', '0', '3', '5', '0', '2'],
      ),
      'hgeo46_two' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.twoCircles,
        labels: ['two', '1<δ=4<5 두 점'],
        markedSides: ['0', '0', '3', '4', '0', '2'],
      ),
      'hgeo47_pts' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.twoCircles,
        labels: ['two', '교점 x=3'],
        markedSides: ['0', '0', '5', '6', '0', '5'],
      ),
      'hgeo48_vert' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.twoCircles,
        labels: ['chord', '공통현 x=3'],
        markedSides: ['0', '0', '5', '6', '0', '5', '1', '0', '-3'],
      ),
      'hgeo48_diag' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.twoCircles,
        labels: ['chord', '공통현 x+y=2'],
        markedSides: ['0', '0', '2.236', '2', '2', '2.236', '1', '1', '-2'],
      ),
      'hgeo73_sep' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.twoCircles,
        labels: ['sep', 'δ=8>4 · 접선 4'],
        markedSides: ['0', '0', '3', '8', '0', '1'],
      ),
      'hgeo73_ext' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.twoCircles,
        labels: ['ext', 'δ=5=3+2 외접 · 3'],
        markedSides: ['0', '0', '3', '5', '0', '2'],
      ),
      'hgeo74_mid' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.circleLineRelation,
        labels: ['two', '중점 (3,0) · x=3'],
        markedSides: ['0', '0', '5', '1', '0', '-3'],
      ),
      'hgeo74_gen' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.circleLineRelation,
        labels: ['two', '중점 (1,2) · x+2y=5'],
        markedSides: ['0', '0', '3.606', '1', '2', '-5'],
      ),
      'hgeo50_pt' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.coordinateDivision,
        labels: ['distance', 'P′', '(2,−1) → (5,3)'],
        markedSides: ['2', '-1', '5', '3', '', '', '', ''],
      ),
      'hgeo50_circ' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.circleEquation,
        labels: ['standard', '(x−3)²+(y−4)²=16'],
        markedSides: ['3', '4', '4'],
      ),
      'hgeo51_x' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.coordinateDivision,
        labels: ['distance', 'P′', 'x축 · (3,−2)→(3,2)'],
        markedSides: ['3', '-2', '3', '2', '', '', '', ''],
      ),
      'hgeo51_circ' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.circleEquation,
        labels: ['standard', 'x축 대칭 · C(3,−1) r=2'],
        markedSides: ['3', '-1', '2'],
      ),
      'hgeo60_order' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.coordinateDivision,
        labels: ['distance', 'P′', 'x축 후 (0,2) → (1,2)'],
        markedSides: ['1', '0', '1', '2', '', '', '', ''],
      ),
      'hgeo60_circ' => const GeometryDiagramExtras(
        kind: GeometryDiagramKind.circleEquation,
        labels: ['standard', '중심 (1,−3) · r=3'],
        markedSides: ['1', '-3', '3'],
      ),
      _ => null,
    };
  }

  static bool hasTheory(String levelId) {
    if (!levelId.startsWith('H-GEO-')) return false;
    final n = int.tryParse(levelId.substring(6));
    return const {
      22,
      23,
      24,
      25,
      26,
      27,
      66,
      28,
      29,
      30,
      31,
      32,
      33,
      34,
      35,
      38,
      71,
      55,
      56,
      57,
      36,
      37,
      58,
      59,
      39,
      40,
      41,
      42,
      43,
      44,
      45,
      46,
      47,
      48,
      49,
      50,
      51,
      60,
      72,
      73,
      74,
    }.contains(n);
  }

  static List<String> pagesFor(String levelId) {
    final n = int.tryParse(levelId.substring(6)) ?? 0;
    return switch (n) {
      22 => p22,
      23 => p23,
      24 => p24,
      25 => p25,
      26 => p26,
      27 => p27,
      66 => p66,
      28 => p28,
      29 => p29,
      30 => p30,
      31 => p31,
      32 => p32,
      33 => p33,
      34 => p34,
      35 => p35,
      38 => p38,
      71 => p71,
      55 => p55,
      56 => p56,
      57 => p57,
      36 => p36,
      37 => p37,
      58 => p58,
      59 => p59,
      39 => p39,
      40 => p40,
      41 => p41,
      42 => p42,
      43 => p43,
      44 => p44,
      45 => p45,
      46 => p46,
      47 => p47,
      48 => p48,
      49 => p49,
      50 => p50,
      51 => p51,
      60 => p60,
      72 => p72,
      73 => p73,
      74 => p74,
      _ => const [],
    };
  }

  // ═══════════════════════════════════════════════════════════
  // 평면좌표 · 거리 (H-GEO-22 ~ 27)
  // ═══════════════════════════════════════════════════════════

  static final p22 = <String>[
    d(
      '【1. 수직선 위 거리】\n'
          '두 점 A(a), B(b)\n'
          'AB = |b − a|\n'
          '거리는 항상 0 이상\n'
          '한 줄: 칸 수 = 좌표 차이의 절댓값',
      '수직선에서 거리는 “몇 칸 떨어져 있는가”이야. 3에서 7까지도, 7에서 3까지도 4칸이야. 좌표를 빼면 방향 때문에 음수가 나올 수 있어, 길이만 남기려고 절댓값을 붙여.\n'
          'b−a는 방향이 있는 차이야. A=7, B=3이면 3−7=−4(왼쪽 4칸)이고, 거리는 |−4|=4야.',
    ),
    d(
      '【2. 음수일 때】\n'
          '공식은 그대로 |b−a|\n'
          '|5−(−2)| = |5+2| = 7\n'
          '같은 쪽: 절댓값의 차\n'
          '반대쪽: 절댓값의 합\n'
          '한 줄: 빼기 앞 음수는 괄호',
      '빼기 기호와 음수가 붙으면 괄호를 쳐. 둘 다 왼쪽(음수)이면 8−3=5처럼 절댓값의 차로도 돼. 원점을 건너면 두 절댓값을 더해.',
    ),
    d(
      '【3. 예제】\n유형1\n'
          'A=−7, B=4일 때 AB는?\n'
          'AB = |4−(−7)| = 11\n'
          '한 줄: 괄호 → 절댓값 → 칸 검산',
      '① 4−(−7)=4+7=11.\n'
          '② |11|=11.\n'
          '③ 원점을 건너므로 |−7|+|4|=11과 같아.\n'
          '오른쪽 도형 탭의 수직선에서 −7과 4 사이 칸을 세어 봐.',
      'hgeo22_numberline',
    ),
    d(
      '【4. 역산】\n유형2\n'
          'A=3, AB=5, B는 A의 오른쪽\n'
          'B = 3+5 = 8\n'
          '왼쪽이면 B = 3−5 = −2\n'
          '한 줄: 오른쪽 +, 왼쪽 −',
      '거리가 주어지고 방향이 있으면 좌표를 거꾸로 찾아. ① 출발 3. ② 오른쪽으로 5칸 → 8. 검산: |8−3|=5.',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          'A=5, B=1에 대한 설명으로 옳은 것은?\n'
          '거리 AB는 4이다\n'
          '한 줄: 거리 = |차|, 변위 = 차',
      '유형3 · 변위와 거리를 구분하는 설명.\n'
          '① |1−5|=4 이므로 거리 AB는 4야.\n'
          '② 1−5=−4는 방향이 있는 차이(변위)이지 거리가 아니야.\n'
          '③ “방향과 거리는 항상 같다”, “음수면 거리를 못 구한다”는 옳지 않아.',
    ),
    d(
      '【6. 실수】\n'
          '1−5=−4를 거리로 쓰기\n'
          '순서를 바꾸면 답이 달라진다고 생각\n'
          '한 줄: 답이 음수면 절댓값을 빠뜨린 것',
      '−4는 방향이 있는 차이이지 거리가 아니야. |5−1|=|1−5|=4. A와 B를 바꿔도 거리는 같아.',
    ),
    d(
      '【7. 다음】\n'
          '수직선: 한 축만 |차|\n'
          '다음: 가로·세로를 함께 재는 평면 거리',
      '다음 단원에서는 Δx와 Δy로 직각삼각형을 만들고, 빗변이 곧은 거리가 돼.',
    ),
    d(
      '【8. 최종정리】\nAB = |b − a|\n거리는 항상 0 이상\n오른쪽 +, 왼쪽 −\n변위 ≠ 거리',
      '풀이 순서\n① 두 좌표를 적어.\n② 빼기 앞 음수는 괄호를 쳐.\n③ 절댓값을 붙여 거리를 구해.\n④ 답이 음수이면 절댓값을 빠뜨린 것이야.',
    ),
  ];

  static final p23 = <String>[
    d(
      '【1. 평면 거리】\n'
          '가로 Δx, 세로 Δy\n'
          'd = √(Δx²+Δy²)\n'
          '한 줄: 곧은 거리 = 직각삼각형의 빗변',
      '격자길을 따라가면 |Δx|+|Δy|이지만, 두 점을 곧게 이은 길이는 빗변이야. 가로 3·세로 4를 더하면 7이고, 빗변은 5야. 제곱이라 부호는 길이에 영향을 주지 않아.',
    ),
    d(
      '【2. 계산 순서】\n'
          '① 어느 축이 변하는지 본다\n'
          '② Δx, Δy를 제곱해 더한다\n'
          '③ 제곱근. √25=5, √8=2√2\n'
          '같은 x → |y₂−y₁|, 같은 y → |x₂−x₁|\n'
          '한 줄: 축 평행이면 다시 |차|',
      '먼저 x와 y 중 실제로 달라진 쪽을 봐. 한쪽 차이가 0이면 수직선 거리와 같아. 특수비 3-4-5, 5-12-13이 보이면 바로 읽어.',
    ),
    d(
      '【3. 예제】\n유형1\n'
          'A(1, 8), B(−6, 8)의 거리는?\n'
          'y가 같음 → |1−(−6)|=7\n'
          '한 줄: 세로가 안 변하면 가로만',
      '① y좌표가 같아 수평선 위의 두 점이야.\n'
          '② 가로만 |1−(−6)|=7.\n'
          '③ 일반 공식 √(7²+0²)=7로도 같아.\n'
          '오른쪽 도형 탭에서 두 점이 같은 높이에 있는지 확인해.',
      'hgeo23_plane',
    ),
    d(
      '【4. 역산】\n유형2\n'
          'A(2, 5), AB=6, B는 A와 같은 높이, 오른쪽\n'
          'B = (2+6, 5) = (8, 5)\n'
          '한 줄: 축이 고정이면 수직선 역산',
      '같은 y이면 x만 움직여. ① 출발 x=2. ② 오른쪽으로 6 → 8. 검산: |8−2|=6, y는 그대로 5.',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          'A(0, 0), B(3, 4)의 거리는?\n'
          'd=5\n'
          '유형4\nA(0, 0), B(1, 2)의 거리는?\n'
          'd=√5\n'
          '한 줄: 특수비는 정수, 아니면 근호',
      '유형3 · 빗변 거리 · 근호 거리.\n'
          '① Δx=3, Δy=4. 3²+4²=25, √25=5. 격자길 7이 아니야.\n'
          '② Δx=1, Δy=2. 1+4=5, √5. 더 이상 고치지 않아.\n'
          '오른쪽 도형 탭은 ①의 직각삼각형이야.',
      'hgeo23_triple',
    ),
    d(
      '【6. 실수】\n'
          '3+4=7을 빗변으로 쓰기\n'
          '답을 √25로 남기기\n'
          '한 줄: 제곱 · 합 · 제곱근',
      '가로 3·세로 4의 곧은 거리는 7이 아니라 5야. 완전제곱은 정수로 고쳐.',
    ),
    d(
      '【7. 다음】\n'
          '두 점이 모두 주어질 때: 이 장의 공식\n'
          '다음: 거리는 알고 좌표 하나가 미지',
      '다음 단원에서는 d=k가 방정식이 돼. 양변을 제곱해 ± 해 중 조건에 맞는 값을 골라.',
    ),
    d(
      '【8. 최종정리】\nd = √(Δx²+Δy²)\n축 평행이면 |차|\n3-4-5는 바로 읽기\n격자길 ≠ 곧은 거리',
      '풀이 순서\n① Δx, Δy를 구해.\n② 한쪽이 0이면 절댓값만 써.\n③ 제곱해 더한 뒤 제곱근을 구해.\n④ 가로+세로는 격자길이므로 답이 아니야.',
    ),
  ];

  static final p24 = <String>[
    d(
      '【1. 거리가 주어지고 좌표가 비면】\n'
          '√(Δx²+Δy²) = k  →  Δx²+Δy² = k²\n'
          '한 줄: 거리 조건이 이차방정식이 된다',
      '앞에서는 두 점을 알고 길이를 구했어. 이제 길이 k는 알고 좌표 하나가 비어 있어. 제곱근을 없애려고 양변을 제곱해. 거리 k는 0 이상이라 제곱해도 해가 늘지 않아.',
    ),
    d(
      '【2. 예제】\n유형1\n'
          'A(−2, 0), B(4, k), AB=10, k>0\n'
          '6²+k²=10² → k=±8 → k=8\n'
          '한 줄: 제곱 → ± → 조건으로 하나',
      '① 가로 4−(−2)=6, 세로 k−0=k.\n'
          '② 6²+k²=10² → k²=64 → k=±8.\n'
          '③ k>0 이므로 k=8.\n'
          '조건이 없으면 ± 둘 다 답이야.\n'
          '오른쪽 도형 탭: B는 점선 x=4 위에 있어. (4, k) 꼴의 자취야.',
      'hgeo24_vline',
    ),
    d(
      '【3. 그림으로 보기】\n'
          'A에서 거리 10인 점은 원 위\n'
          'x=4인 점은 수직선 위\n'
          '두 조건을 동시에 만족 → 교점 (4, ±8)\n'
          '한 줄: 뒤에서 이 식이 원의 정의가 된다',
      '오른쪽 도형 탭: 점선 원은 “A까지 거리 10”인 점의 자취야. 주황 선은 x=4야. 교점이 (4, 8), (4, −8)이야. 원의 방정식을 아직 배우지 않아도, 거리가 일정하면 원이 돼. k>0이면 위쪽만 골라.',
      'hgeo24_locus',
    ),
    d(
      '【4. 역산】\n유형2\n'
          'A(0, 0)에서 거리 5, x=3인 점의 y는?\n'
          '3²+y²=25 → y=±4\n'
          '가능한 y의 합은 0\n'
          '한 줄: 조건이 없으면 ±를 모두 남긴다',
      '① 3²+y²=5².\n'
          '② y²=16, y=±4.\n'
          '③ 합 4+(−4)=0. “위쪽”이 있으면 +4만 골라.',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          'A(1, 2), B(x, 6), AB=5, x>1\n'
          'x=4\n'
          '유형4\nA(1, 2), B(4, k), AB=5일 때\n'
          'k가 만족하는 식은 (k−2)²=16\n'
          '한 줄: 미지 x도 같고, 식만 물을 수도 있다',
      '유형3 · 미지 x · 식이 맞는지 고르기.\n'
          '① Δy=4. (x−1)²+16=25 → (x−1)²=9 → x−1=±3. x>1이므로 x=4.\n'
          '② Δx=3. 9+(k−2)²=25 → (k−2)²=16. k−2=5로 두면 제곱을 빠진 것이야.',
    ),
    d(
      '【6. 실수】\n'
          '6+k=10 으로 풀기\n'
          'k=−5를 거리로 두기\n'
          '한 줄: 반드시 제곱의 합',
      '거리 조건을 일차로 바꾸면 안 돼. 6²+k²=10²이야. 거리 자체는 음수가 될 수 없어.',
    ),
    d(
      '【7. 다음】\n'
          '한 점까지 거리 k → 이 장\n'
          '다음: 두 점까지 거리가 같다 PA=PB',
      '등거리는 제곱해서 전개하면 x²이 지워져 일차식이 돼.',
    ),
    d(
      '【8. 최종정리】\nAB=k → 양변 제곱\n(x−x₁)²+(y−y₁)²=k²\n±해 중 조건에 맞는 값\n거리는 음수가 될 수 없음',
      '풀이 순서\n① 고정된 점과 미지 점을 적어.\n② 거리 공식에 넣고 양변을 제곱해.\n③ 이차방정식을 풀어.\n④ 문제의 범위(양수, x>1 등)로 해를 골라.',
    ),
  ];

  static final p25 = <String>[
    d(
      '【1. 축 위 등거리】\n'
          'x축 위 → P(a, 0)\n'
          'PA=PB 대신 PA²=PB²\n'
          '전개하면 a²이 지워져 일차식\n'
          '한 줄: 축을 좌표에 넣고 제곱을 같게',
      'P가 x축 위이면 y=0이라 P(a,0)으로 둬. 거리의 제곱이 같으면 제곱근 없이 계산할 수 있어. 양변을 전개하면 a²이 서로 빠져 일차식이 돼. “y축 위”면 P(0, b)로 둬.',
    ),
    d(
      '【2. 예제】\n유형1\n'
          'A(−2, 1), B(2, 3), P(a, 0), PA=PB\n'
          'a=1, P(1, 0)\n'
          '한 줄: 제곱 → 전개 → a² 소거',
      '① PA²=(a+2)²+1, PB²=(a−2)²+9.\n'
          '② (a+2)²+1=(a−2)²+9.\n'
          '③ a²+4a+4+1=a²−4a+4+9 → 8a=8 → a=1.\n'
          '중점 (0, 2)는 x축 위가 아니야. 오른쪽 도형 탭에서 P가 x축 위에 있는지 확인해.',
      'hgeo25_equal',
    ),
    d(
      '【3. 심화 · 점들이 모이면】\n'
          '축 조건이 없으면 PA=PB인 점은 많음\n'
          '그 자취 = AB의 수직이등분선\n'
          '한 줄: 지금은 축과의 교점만 구한다',
      '오른쪽 도형 탭의 점선이 AB의 수직이등분선(등거리 점의 자취)이야. P는 그 직선과 x축의 교점이야. 중점은 그 직선 위의 한 점일 뿐, 축 위 답은 따로 구해.',
      'hgeo25_bisector',
    ),
    d(
      '【4. 역산】\n유형2\n'
          'P(1, 0)이 A(−2, 1), B(2, k)에서 등거리\n'
          'k=3\n'
          '한 줄: P를 알고 B의 좌표를 찾는다',
      '① PA²=(1+2)²+1=10.\n'
          '② PB²=(1−2)²+(0−k)²=1+k².\n'
          '③ 1+k²=10 → k²=9 → k=±3. B가 위쪽이면 k=3.',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          'y축 위 P(0, b), A(4, 2), B(−2, 8)\n'
          'b=4, P(0, 4)\n'
          '유형4\nx축 위 등거리 점의 자취는?\n'
          'AB의 수직이등분선과 x축의 교점\n'
          '한 줄: y축이면 P(0, b), 자취는 교점',
      '유형3 · y축 위 등거리 · 자취 고르기.\n'
          '① PA²=16+(b−2)², PB²=4+(b−8)².\n'
          '16+(b−2)²=4+(b−8)² → b=4.\n'
          '② 중점 자체나 원점이 아니야. 축 위라는 조건과 수직이등분선이 만나는 한 점이야.\n'
          '오른쪽 도형 탭에서 P가 y축 위에 있는지 봐.',
      'hgeo25_yaxis',
    ),
    d(
      '【6. 실수】\n'
          '중점을 바로 P로 쓰기\n'
          'x축과 y축을 바꾸기\n'
          '한 줄: 축 이름을 먼저 표시',
      'A(−2,1), B(2,3)의 중점은 (0,2)이지 (1,0)이 아니야. “x축 위”면 y=0이야.',
    ),
    d(
      '【7. 다음】\n'
          '같은 거리 → 이 장\n'
          '다음: AP+BP가 최소인 점 (대칭)',
      '등거리와 최단 합은 다른 점이야. 합의 최소는 한 점을 축에 대칭해.',
    ),
    d(
      '【8. 최종정리】\nP는 축 위 좌표로 두기\nPA²=PB²로 제곱근 제거\n전개하면 이차항이 소거\n중점 ≠ 축 위 등거리 점',
      '풀이 순서\n① 축 조건을 좌표에 넣어. x축이면 P(a,0).\n② PA²=PB²로 식을 세워.\n③ 전개해 a를 구해.\n④ 중점을 바로 P로 쓰지 않아.',
    ),
  ];

  static final p26 = <String>[
    d(
      '【1. 합이 최소일 때】\n'
          '같은 쪽 A, B → 한 점을 축에 대칭\n'
          'BP = B′P 이므로 AP+BP = AP+B′P\n'
          '최단은 곧은 선 AB′와 축의 교점\n'
          '한 줄: 거울에 비추어 곧은 선으로 잇기',
      '축 위 임의의 P에 대해 대칭이면 BP=B′P야. 꺾인 길 AP+B′P의 최단은 선분 AB′이야. 오른쪽 도형 탭에서 거울(x축), B′, 곧은 선 AB′와 교점 P를 봐.',
      'hgeo26_reflect',
    ),
    d(
      '【2. 예제】\n유형1\n'
          'A(0, 2), B(8, 4), x축 위 P\n'
          'B′(8, −4) → P(8/3, 0)\n'
          '한 줄: 대칭 → 기울기 → y=0',
      '① B를 x축 대칭: (8, 4)→(8, −4).\n'
          '② m=(−4−2)/(8−0)=−6/8=−3/4.\n'
          '③ y−2=−(3/4)x, y=0 → 2=(3/4)x → x=8/3. P(8/3, 0).\n'
          '높이가 같으면 제곱합의 답과 우연히 같아지므로, 이 예는 높이를 다르게 두었어. 오른쪽 도형 탭의 점선이 곧은 선 AB′이야.',
      'hgeo26_reflect',
    ),
    d(
      '【3. 같은 쪽 · 다른 쪽】\n'
          '같은 쪽: 대칭이 필요\n'
          '다른 쪽: AB와 축의 교점이 이미 최단\n'
          '한 줄: 축을 건너면 곧은 선이 최단',
      'A와 B가 축의 반대쪽이면 선분 AB가 축과 만나. 그때는 대칭이 필요 없어. 같은 쪽을 그냥 이으면 축을 안 지나거나 최단이 아니야.',
    ),
    d(
      '【4. 역산】\n유형2\n'
          'B(8, 4)의 x축 대칭점은?\n'
          'B′(8, −4)\n'
          '한 줄: x는 그대로, y만 부호를 바꾼다',
      'x축 대칭은 (x, y)→(x, −y)이야. ① x=8 유지. ② y=4 → −4. 검산: 축까지 거리가 같고, 축을 사이에 둬.',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          '앞 예제 A(0, 2), B(8, 4)에서\n'
          'AP+BP의 최솟값은?\n'
          'AB′=√(8²+(−6)²)=10\n'
          '유형4\n같은 쪽일 때 방법으로 옳은 것은?\n'
          'B를 대칭한 뒤 A와 이은 직선∩x축\n'
          '한 줄: 점은 교점, 길이는 AB′',
      '유형3 · 최솟값 길이 · 방법 고르기.\n'
          '① P를 다시 구할 필요 없어. 최솟값=AB′=√(64+36)=10.\n'
          '② 중점을 x축에 내린 발, 원점, A와 B를 그냥 이은 교점은 답이 아니야. 같은 쪽을 그냥 이으면 축을 안 지날 수 있어.',
    ),
    d(
      '【6. 실수】\n'
          '중점 (4, 3)을 P로 쓰기\n'
          'AP²+BP² 방법으로 풀기\n'
          '한 줄: ²가 없으면 거울, 있으면 평균',
      '중점은 축 위가 아닐 수 있어. AP+BP(합)와 AP²+BP²(제곱합)는 다른 점이야.',
    ),
    d(
      '【7. 다음】\n'
          '합의 최소 → 대칭\n'
          '다음: AP²+BP²의 최소 (두 x의 평균)',
      '제곱합은 거울이 아니라 중점의 축 정사영이야. 문제를 읽자마자 ²가 있는지 봐.',
    ),
    d(
      '【8. 최종정리】\nAP+BP 최소 → 거울 대칭\nB′를 축 너머에 찍고 AB′∩축\n최솟값 = AB′\n중점·원점은 답이 아님',
      '풀이 순서\n① ²가 없으면 합의 최소야.\n② 축 반대쪽에 B의 대칭점 B′를 찍어.\n③ 직선 AB′와 축의 교점이 P야.\n④ 최솟값은 AB′ 길이야.',
    ),
  ];

  static final p27 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '앞: AP+BP → 대칭(거울)\n'
          '지금: AP²+BP² → 평균\n'
          'P(x, 0), f(x)=AP²+BP²\n'
          '한 줄: 제곱합의 최소는 이차함수 꼭짓점',
      'f(x)=(x−x₁)²+y₁²+(x−x₂)²+y₂². 전개하면 x² 계수가 2인 이차함수야.\n'
          '이 단원은 “거리 제곱의 합이 최소”일 때 써.',
    ),
    d(
      '【2. 왜 두 x의 평균인가】\n'
          'f(x)=2x²−2(x₁+x₂)x+상수\n'
          '꼭짓점 x=(x₁+x₂)/2\n'
          '한 줄: 축 위에서는 두 x의 평균',
      '제곱을 펼치면 일차항 계수가 −2(x₁+x₂)이야. 꼭짓점 공식 −b/(2a)에 넣으면 (x₁+x₂)/2야.\n'
          'y좌표는 축 위이므로 0이야. 두 점의 가운데 점 자체를 P로 쓰지 마.',
    ),
    d(
      '【3. 예제】\n유형1\n'
          'A(0, 2), B(6, 4), P(x, 0)\n'
          'x=(0+6)/2=3\n'
          '최솟값=13+25=38\n'
          '한 줄: x만 평균하고 대입',
      '① P의 x는 두 x의 평균 3. P(3, 0).\n'
          '② AP²=(3−0)²+2²=13, BP²=(3−6)²+4²=25.\n'
          '③ 합 38. 오른쪽 도형 탭에서 P가 x축 위에 있는지 봐.',
      'hgeo27_sqsum',
    ),
    d(
      '【4. 역산】\n유형2\n'
          'P(3, 0)이 제곱합 최소\n'
          'A(0, 2), B(k, 4)\n'
          'k=6\n'
          '한 줄: P의 x = 두 x의 평균',
      '① (0+k)/2=3 → k=6.\n'
          '② 검산: AP²+BP²의 꼭짓점이 x=3이야.',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          '앞 예제에서 최솟값은 38\n'
          '유형4\nP의 위치로 옳은 것은?\n'
          '두 x의 평균을 가진 축 위 점\n'
          '한 줄: 점은 평균, 값은 대입',
      '유형3 · 최솟값 · 방법 고르기.\n'
          '① x를 구한 뒤 제곱합에 넣어.\n'
          '② 대칭한 뒤 잇는 교점, AB와 축의 교점, 원점은 답이 아니야. ²가 보이면 평균이야.',
    ),
    d(
      '【6. 실수】\n'
          '대칭을 그대로 쓰기\n'
          '가운데 점 (3, 3)을 P로 쓰기\n'
          '한 줄: ²가 있으면 평균, 없으면 거울',
      '가운데 점 (3, 3)은 축 위가 아니야. P는 (3, 0)이야. AP+BP와 섞지 마.',
    ),
    d(
      '【7. 다음】\n'
          '제곱합 → 두 x의 평균, P는 축 위\n'
          '다음: 선분의 한가운데(중점)',
      '다음 단원에서는 두 점 좌표를 각각 2로 나눈 평균이 중점이야. 지금 쓰는 “두 x의 평균”이 그 가로 좌표와 같아.',
    ),
    d(
      '【8. 최종정리】\nAP²+BP² 최소 → 두 x의 평균\nP는 축 위 (x, 0)\n가운데 점의 y는 쓰지 않음\n² 없으면 거울(앞 장)',
      '풀이 순서\n① 식에 ²가 있는지 봐.\n② P의 x=(x₁+x₂)/2 를 구해.\n③ 최솟값을 물으면 그 x를 대입해.\n④ 가운데 점 (평균 x, 평균 y)를 P로 쓰지 않아.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // 내분 · 외분 · 중점 · 무게중심 (H-GEO-66, 28–35)
  // ═══════════════════════════════════════════════════════════

  static final p66 = <String>[
    d(
      '【1. 수직선 내분】\n'
          'AP:PB = m:n\n'
          'P = (n·A + m·B)/(m+n)\n'
          'P는 선분 AB의 안쪽\n'
          '한 줄: 맞은편 비를 곱한 가중 평균',
      '중점은 정가운데였어. 지금은 1:2처럼 가운데가 아닌 비로 나눠. 전체를 m+n등분하면 A에서 m칸 간 곳이 P야.\n'
          'A에는 n(맞은편 비), B에는 m을 곱해. B 쪽 비 m이 크면 P는 B에 가까워.',
    ),
    d(
      '【2. 왜 맞은편 비인가】\n'
          'm이 크면 P는 B 근처\n'
          '한 줄: 가까운 쪽의 비가 작다',
      '시소로 생각하면 받침 P에 가까운 쪽에 가벼운 무게를 둬. A 쪽에 n, B 쪽에 m을 올리면 AP:PB=m:n이 돼.\n'
          '같은 쪽 비를 곱하면 위치가 뒤집혀.',
    ),
    d(
      '【3. 예제】\n유형1\n'
          'A=2, B=8, AP:PB=1:2\n'
          'P=(2·2 + 1·8)/3=4\n'
          '한 줄: 2──4──────8',
      '① 비 1:2 → A에는 맞은편 n=2, B에는 m=1.\n'
          '② P=(2·2+1·8)/3=12/3=4.\n'
          '③ 칸 2──4──────8 → AP:PB=2:4=1:2.\n'
          '※ 주의: A에 1, B에 2를 곱하면 (2+16)/3=6. 2──6──8은 2:1이라서 이 문제의 답이 아니다.\n'
          '오른쪽 도형 탭의 수직선에서 칸을 세어 봐.',
      'hgeo66_numberline',
    ),
    d(
      '【4. 역산】\n유형2\n'
          'A=2, B=8, P=4일 때\n'
          'AP:PB에서 앞의 수는?\n'
          '1\n'
          '한 줄: 칸 비 = AP:PB',
      '① AP=|4−2|=2, PB=|8−4|=4.\n'
          '② 2:4=1:2. 앞의 수는 1이야.\n'
          '③ 공식 검산: (2·2+1·8)/3=4.',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          '같은 A, B에서 2:1이면 P=6\n'
          '유형4\n1:1이면 P=5 (앞에서 배운 중점)\n'
          '한 줄: 비가 바뀌면 칸이 바뀐다',
      '유형3 · 다른 비 · 중점과의 연결.\n'
          '① 맞은편 A에 1, B에 2. (1·2+2·8)/3=18/3=6.\n'
          '② 1:1은 (2+8)/2=5. 중점 공식과 같아.',
    ),
    d(
      '【6. 계산 주의】\n'
          '같은 예 A=2, B=8, 1:2\n'
          '틀린 곱 → P=6 (2:1)\n'
          '한 줄: A에는 맞은편 n을 곱한다',
      '앞 장과 같은 수 A=2, B=8, AP:PB=1:2로 계산해.\n'
          '① 올바른 식: A에 n=2, B에 m=1. P=(2·2+1·8)/3=4.\n'
          '② 틀린 식: A에 m=1, B에 n=2. P=(1·2+2·8)/3=6.\n'
          '③ 6은 2──6──8, 비 2:1이다. 1:2를 물었으면 답이 아니다.\n'
          '※ 주의: 계산 후 칸 비 AP:PB가 문제의 m:n과 같은지 본다. P는 A와 B 사이여야 한다.',
    ),
    d(
      '【7. 다음】\n'
          '수직선 내분 → 이 장\n'
          '다음: 같은 공식을 x, y에 각각',
      '가로·세로에 같은 공식을 각각 쓰면 좌표평면의 내분점이야.',
    ),
    d(
      '【8. 최종정리】\nP = (nA + mB)/(m+n)\n맞은편 비를 곱한다\nP는 A와 B 사이\n1:1이면 중점',
      '풀이 순서\n① 비 m:n과 두 좌표를 적어.\n② A에 n, B에 m을 곱해.\n③ 분모 m+n으로 나눠.\n④ 칸 비 AP:PB로 검산해.',
    ),
  ];

  static final p28 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '수직선: P=(nA+mB)/(m+n)\n'
          '평면: x, y에 같은 식을 따로\n'
          '한 줄: 가로 가중평균, 세로 가중평균',
      'Pₓ = (n x₁ + m x₂)/(m+n), Pᵧ = (n y₁ + m y₂)/(m+n). P는 여전히 선분 AB 위에 있어.\n'
          '이 단원은 좌표가 주어진 두 점을 m:n으로 나눌 때 써.',
    ),
    d(
      '【2. 공식 읽기】\n'
          '맞은편: A에 n, B에 m\n'
          '분모 m+n\n'
          '한 줄: B 쪽 비 m이 크면 P가 B에 가깝다',
      '1:2이면 A에서 가까운 쪽(전체의 1/3)이야. 2:1이면 B에 가까워. 1:1이면 앞에서 배운 중점이야.',
    ),
    d(
      '【3. 예제】\n유형1\n'
          'A(2, 4), B(8, 10), 1:2\n'
          'P( (2·2+1·8)/3, (2·4+1·10)/3 ) = (4, 6)\n'
          '한 줄: x, y를 같은 비로',
      '① 비 1:2 → A에 맞은편 n=2, B에 m=1, 분모 3.\n'
          '② Pₓ=(2·2+1·8)/3=4, Pᵧ=(2·4+1·10)/3=6. P(4, 6).\n'
          '③ P는 A에서 전체의 1/3, 선분 안쪽.\n'
          '※ 주의: A에 1, B에 2를 곱하면 Pₓ=(2+16)/3=6. (6,8)은 2:1 내분점이라 이 문제의 답이 아니다.',
      'hgeo28_internal',
    ),
    d(
      '【4. 역산】\n유형2\n'
          'A(0, 0), P(2, 1)이 1:2 내분점\n'
          'B의 x는?\n'
          '6\n'
          '한 줄: 공식에 P를 넣고 B를 푼다',
      '① Pₓ=(2·0+1·x)/3=2 → x/3=2 → x=6.\n'
          '② y도 (2·0+1·y)/3=1 → y=3. B(6, 3).',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          '1:1이면 중점 (2+8)/2=5, (4+10)/2=7\n'
          '유형4\n같은 점에서 P의 x만 물으면 4\n'
          '한 줄: 1:1은 중점, 한 좌표만 물을 수도 있다',
      '유형3 · 중점과 연결 · 한 좌표.\n'
          '① 맞은편 비가 둘 다 1이면 평균이야.\n'
          '② y를 안 구해도 되지만, 검산용으로 같이 적어두면 실수를 줄이야.',
    ),
    d(
      '【6. 계산 주의】\n'
          '같은 예 A(2,4), B(8,10), 1:2\n'
          '틀린 곱 → x=6 (2:1)\n'
          '한 줄: A에는 n, 점은 선분 안',
      '앞 장과 같은 수 A(2,4), B(8,10), 1:2로 계산해.\n'
          '① 올바른 식: Pₓ=(2·2+1·8)/3=4, Pᵧ=(8+10)/3=6 → P(4,6).\n'
          '② 틀린 식: Pₓ=(1·2+2·8)/3=6. (6,8)은 2:1 위치.\n'
          '③ x만 구하고 끝내면 y 검산을 못 한다. P(4,6)이 선분 안인지도 본다.\n'
          '※ 주의: 맞은편 비를 곱했는지, 구한 점이 A와 B 사이인지 한 줄로 확인한다.',
    ),
    d(
      '【7. 다음】\n'
          '두 점과 비 → 내분점\n'
          '다음: 내분점은 알고 끝점이 미지',
      '내분점의 한 좌표가 주어지면 공식에 넣고 일차방정식으로 미지 좌표를 구해.',
    ),
    d(
      '【8. 최종정리】\nPₓ=(n x₁+m x₂)/(m+n)\nPᵧ도 같은 비\n맞은편 곱, 분모 m+n\nP는 선분 안쪽',
      '풀이 순서\n① 비 m:n을 확인해.\n② x, y에 같은 공식을 각각 써.\n③ 1:1이면 중점과 같아.\n④ 같은 쪽 비를 곱하지 않았는지 검산해.',
    ),
  ];

  static final p29 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '앞: 두 점 → 내분점\n'
          '지금: 내분점의 한 좌표 → 미지 k\n'
          '한 줄: 공식에 넣고 일차방정식',
      'Pᵧ = (n·k + m·y₂)/(m+n) = 주어진 값. 양변에 분모만 곱하면 k가 나와.\n'
          '이 단원은 “내분점의 y가 8일 때 A의 y는?”처럼 거꾸로 물을 때 써.',
    ),
    d(
      '【2. 풀이 순서】\n'
          '① 비와 어느 점이 미지인지\n'
          '② 해당 좌표 공식만 쓴다\n'
          '③ 분모 m+n을 곱한다\n'
          '한 줄: 쓰는 좌표만 골라 일차로',
      'x 공식과 y 공식을 섞지 마. y를 물으면 y만 써.',
    ),
    d(
      '【3. 예제】\n유형1\n'
          'A(2, k), B(8, 10), 1:2\n'
          'P의 y좌표가 8 → k=7\n'
          '한 줄: (2k+10)/3=8',
      '① 비 1:2 → A에 n=2, B에 m=1, 분모 3. y만 쓴다.\n'
          '② (2k+10)/3=8 → 2k+10=24 → k=7.\n'
          '③ 검산 P(4, 8). 선분 안인지 도형 탭에서 본다.\n'
          '※ 주의: 분모 3을 빼먹고 2k+10=8로 두면 k=−1. 양변에 m+n을 곱한 뒤에 k를 구한다.',
      'hgeo29_internal',
    ),
    d(
      '【4. 역산】\n유형2\n'
          'A(2, 7), B(x, 11), 1:2\n'
          'P(4, 8)일 때 x는?\n'
          '8\n'
          '한 줄: P의 x 공식에 B를 넣는다',
      '① (2·2+1·x)/3=4 → 4+x=12 → x=8.\n'
          '② B(8, 11). y 검산 (2·7+1·11)/3=8.',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          'A(0, 0), B(6, 9), P(2, 3)\n'
          'AP:PB에서 앞의 수는?\n'
          '1\n'
          '한 줄: 칸 비 = 내분 비',
      '유형3 · P로 비 구하기.\n'
          '① P는 A에서 전체의 1/3. AP:PB=1:2.\n'
          '② 앞의 수는 1이야. 1:1이면 중점 (3, 4.5)가 되어 이 P가 아니야.',
    ),
    d(
      '【6. 계산 주의】\n'
          '같은 예 (2k+10)/3=8\n'
          '분모를 빼면 k=−1\n'
          '한 줄: 먼저 ×(m+n), 다음에 k',
      '앞 장과 같은 식 (2k+10)/3=8로 계산해.\n'
          '① 올바른 식: 양변에 3을 곱해 2k+10=24 → k=7. 검산 P(4,8).\n'
          '② 틀린 식: 분모를 빼고 2k+10=8 → k=−1.\n'
          '③ k=−1이면 A(2,−1), B(8,10)의 1:2 내분은 P(4, 8/3)라서 y=8이 아니다.\n'
          '※ 주의: 공식 왼쪽에 분모 m+n이 있으면 양변에 그 수를 곱한 뒤 미지수를 구한다.',
    ),
    d(
      '【7. 다음】\n'
          '내분점은 알고 끝점이 미지 → 이 장\n'
          '다음: 선분 밖(연장선)의 비, 외분',
      '외분은 분모를 m−n으로 바꾸고, 점은 선분 밖 연장선 위에 있어.',
    ),
  ];

  static final p30 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '내분: 안쪽, 분모 m+n\n'
          '외분: 바깥(연장선), 분모 m−n\n'
          '한 줄: 내분에서 부호만 바꾼 공식',
      'P──A────B 또는 A────B──P. 시소 받침이 바깥에 있는 그림이야.\n'
          'AP:PB=m:n은 길이의 비이고, P는 선분 밖에 있어. 내분 공식의 응용으로 연습해.',
    ),
    d(
      '【2. 왜 분모가 m−n인가】\n'
          '외분: (−n A + m B)/(m−n)\n'
          'm=n 이면 분모 0 → 1:1 외분 없음\n'
          '한 줄: 한쪽 비를 음수로 보면 밖',
      '비 n 앞에 마이너스가 붙고, 분모는 m+(−n)=m−n이야. 1:1 외분은 없어(무한히 먼 점).',
    ),
    d(
      '【3. 예제】\n유형1\n'
          'A(1, 2), B(7, 8), 3:1 외분\n'
          'P(10, 11)\n'
          '한 줄: B 쪽으로 연장된 점',
      '① 외분 3:1 → 분모 m−n=2. Pₓ=(−1·1+3·7)/2=10, Pᵧ=(−2+24)/2=11.\n'
          '② m>n이므로 A→B→P. 가로 차 9와 3, 비 3:1.\n'
          '③ P(10,11)은 B(7,8)보다 밖.\n'
          '※ 주의: 같은 수를 내분(분모 4)하면 Pₓ=(−1+21)/4=5. (5, 6.5)는 선분 안이라 외분이 아니다.',
      'hgeo30_external',
    ),
    d(
      '【4. 역산】\n유형2\n'
          'A(1, 2), B(b, 8)를 3:1 외분한 P의 x가 10\n'
          'b=7\n'
          '한 줄: 외분 공식에 B를 넣는다',
      '① (−1·1+3·b)/2=10 → −1+3b=20 → b=7.\n'
          '② 검산 P(10, 11).',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          '같은 A, B를 1:3 외분 → P(−2, −1)\n'
          '유형4\n1:1 외분은 없다\n'
          '한 줄: m<n이면 A 쪽, m=n이면 불가',
      '유형3 · A쪽 연장 · 1:1 없음.\n'
          '① P=(−3A+B)/(1−3). Pₓ=(−3+7)/(−2)=−2.\n'
          '② 분모가 0이므로 1:1 외분은 구하지 않아.',
    ),
    d(
      '【6. 계산 주의】\n'
          '같은 예 A(1,2), B(7,8), 3:1\n'
          '내분하면 안쪽, 외분이면 밖\n'
          '한 줄: 분모 m−n, 점은 연장선',
      '앞 장과 같은 수 A(1,2), B(7,8), 3:1로 계산해.\n'
          '① 외분: Pₓ=(−1+21)/(3−1)=10, Pᵧ=11. P(10,11)은 B 밖.\n'
          '② 내분으로 잘못 풀면 Pₓ=(2·1+3·7)/4=23/4, 선분 안.\n'
          '③ 답이 A와 B 사이에 있으면 외분이 아니다.\n'
          '※ 주의: “외분”이면 분모 m−n. m=n이면 나누지 않는다(1:1 외분 없음).',
    ),
    d(
      '【7. 다음】\n'
          '두 점과 비 → 외분점\n'
          '다음: 외분점은 알고 끝점이 미지',
      '내분 응용과 풀이 순서는 같고 부호·분모만 달라.',
    ),
  ];

  static final p31 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '앞: 두 점 → 외분점\n'
          '지금: 외분점의 한 좌표 → 미지 k\n'
          '한 줄: 외분 공식 대입, 부호만 조심',
      '내분 응용과 풀이 순서는 같고 부호·분모만 달라. 이 단원은 외분점의 좌표가 일부 주어질 때 써.',
    ),
    d(
      '【2. 풀이 순서】\n'
          '① 외분인지 확인 (밖, m≠n)\n'
          '② 해당 좌표 공식, 분모 m−n\n'
          '③ 점이 연장선 위인지 검산\n'
          '한 줄: 내분과 같은 일차, 부호만 다름',
      '분모가 음수가 되어도 돼. m<n이면 P는 A 쪽 연장이야. 부호를 끝까지 가져가.',
    ),
    d(
      '【3. 예제】\n유형1\n'
          'A(2, k), B(8, 4), 3:1 외분\n'
          'P의 y좌표가 2 → k=8\n'
          '한 줄: (12−k)/2=2',
      '① 외분 3:1, y만. (−k+3·4)/(3−1)=2 → (−k+12)/2=2 → k=8.\n'
          '② P(11, 2). 순서 A(2,8)→B(8,4)→P(11,2).\n'
          '③ P는 B 밖.\n'
          '※ 주의: 내분 (2k+4)/4=2로 풀면 k=2. k=2는 선분 안 이야기라 외분 답이 아니다.',
      'hgeo31_external',
    ),
    d(
      '【4. 역산】\n유형2\n'
          'A(0, 0), B(b, 6)를 2:1 외분\n'
          'P의 x가 8일 때 b는?\n'
          '4\n'
          '한 줄: 외분 x 공식에 B를 넣는다',
      '① (−1·0+2·b)/(2−1)=8 → 2b=8 → b=4.\n'
          '② B(4, 6), P(8, ?). 선분 밖인지 확인해.',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          '같은 문제를 내분으로 풀면 k=2\n'
          '그 점은 선분 안 → 외분이 아님\n'
          '한 줄: “외분” 글자를 먼저 표시',
      '유형3 · 내분과 섞지 않기.\n'
          '내분이면 (2k+4)/4=2 → k=2. k=2는 안쪽 이야기야.',
    ),
    d(
      '【6. 계산 주의】\n'
          '같은 예 (−k+12)/2=2\n'
          '내분으로 풀면 k=2 (안쪽)\n'
          '한 줄: 외분이면 분모 m−n, 점은 밖',
      '앞 장과 같은 식 (−k+12)/2=2로 계산해.\n'
          '① 외분: 양변에 2를 곱해 −k+12=4 → k=8. P(11,2)는 B 밖.\n'
          '② 내분으로 잘못 풀면 (2k+4)/4=2 → k=2. A(2,2)–P–B(8,4)는 선분 안.\n'
          '③ 문제 글자에 “외분”이 있으면 답이 선분 안인지 먼저 본다.\n'
          '※ 주의: 내분 분모 m+n과 외분 분모 m−n을 한 줄에 적어 두고 대입한다.',
    ),
    d(
      '【7. 다음】\n'
          '외분 미지 좌표 → 이 장\n'
          '다음: 세 점의 평균(무게중심)',
      '두 점의 평균이 중점이었어. 삼각형에서는 세 꼭짓점의 평균이 무게중심이야.',
    ),
  ];

  static final p32 = <String>[
    d(
      '【1. 중점】\n'
          'M = ((x₁+x₂)/2, (y₁+y₂)/2)\n'
          '두 점의 정가운데\n'
          '한 줄: 가로 평균, 세로 평균',
      '이 단원은 선분의 한가운데를 찾을 때 써. 각 좌표를 더해 2로 나눠.\n'
          '짝수 합이면 정수 좌표가 돼.',
    ),
    d(
      '【2. 왜 평균인가】\n'
          'M = A + (B−A)/2 = (A+B)/2\n'
          '한 줄: 시작점 + 변위의 절반',
      'A에서 B로 가는 변위를 반만 가면 가운데야. 거리의 절반을 공식에 넣는 것이 아니야. 좌표를 평균해야 해.',
    ),
    d(
      '【3. 예제】\n유형1\n'
          'A(−4, 2), B(4, 8)\n'
          'M( (−4+4)/2, (2+8)/2 ) = (0, 5)\n'
          '한 줄: 합을 2로 나눈다',
      '① x: (−4+4)/2=0.\n'
          '② y: (2+8)/2=5.\n'
          '③ 축 위도 같아. A(−3, 0), B(5, 0) → M(1, 0).\n'
          '오른쪽 도형 탭에서 M이 선분 한가운데인지 봐.',
      'hgeo32_mid',
    ),
    d(
      '【4. 역산】\n유형2\n'
          'A(−4, 2), M(0, 5)\n'
          'B = 2M − A = (4, 8)\n'
          '한 줄: 두 배 하고 빼기',
      '① x: 2·0 − (−4)=4.\n'
          '② y: 2·5 − 2=8.\n'
          '③ 검산: 중점 ((−4+4)/2, (2+8)/2)=(0, 5).',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          '중점 공식으로 알맞은 것은?\n'
          '((x₁+x₂)/2, (y₁+y₂)/2)\n'
          '유형4\nA(1, 2), B(5, 8)의 중점의 x는?\n'
          '3\n'
          '한 줄: 공식 확인, 한 좌표만 물을 수도 있다',
      '유형3 · 공식 고르기 · 한 좌표.\n'
          '① (x₁+x₂, y₁+y₂)는 나누기를 빠진 합이야.\n'
          '② (1+5)/2=3. y는 검산용으로 (2+8)/2=5야.',
    ),
    d(
      '【6. 실수】\n'
          '더하기만 하고 나누지 않기\n'
          '거리의 절반으로 착각\n'
          '한 줄: 좌표를 평균한다',
      'A(1,2), B(5,8)에서 AB=10의 절반 5는 중점 좌표가 아니야. (1+5, 2+8)=(6, 10)도 합일 뿐이야. 2로 나누어야 (3, 5)이야.',
    ),
    d(
      '【7. 다음】\n'
          '두 점 → 중점\n'
          '다음: 중점은 알고 끝점이 미지',
      '중점이 주어지면 B=2M−A로 한 끝점을 구해. 한 좌표씩 일차방정식이야.',
    ),
    d(
      '【8. 최종정리】\nM=((x₁+x₂)/2, (y₁+y₂)/2)\n가로 평균, 세로 평균\n합만 적으면 오답\n거리의 절반 ≠ 중점',
      '풀이 순서\n① 두 x를 더해 2로 나눠.\n② 두 y를 더해 2로 나눠.\n③ 한 좌표만 물어도 공식은 같아.\n④ 합 (x₁+x₂, y₁+y₂)를 중점으로 쓰지 않아.',
    ),
  ];

  static final p33 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '앞: 두 점 → 중점\n'
          '지금: 중점과 한 점 → 다른 점\n'
          '2M = A+B,  B=2M−A\n'
          '한 줄: 두 배 하고 빼기',
      '이 단원은 중점이 주어지고 한 끝점 또는 좌표 합을 물을 때 써. (a+6)/2=4 → a=2처럼 한 좌표씩 풀어.',
    ),
    d(
      '【2. 왜 2M=A+B인가】\n'
          'M=(A+B)/2 의 양변×2\n'
          '한 줄: 평균의 정의를 거꾸로',
      'a+b를 물으면 두 식을 더하면 빨라. B=M−A로 쓰면 가운데가 깨져.',
    ),
    d(
      '【3. 예제】\n유형1\n'
          'A(a, 2), B(6, b), M(4, 5)\n'
          'a+b=10\n'
          '한 줄: 각 좌표를 2M으로',
      '① x: (a+6)/2=4 → a=2.\n'
          '② y: (2+b)/2=5 → b=8.\n'
          '③ a+b=10. 검산: ((2+6)/2, (2+8)/2)=(4, 5).',
    ),
    d(
      '【4. 역산】\n유형2\n'
          'M(4, 5), A(2, 2)일 때 B는?\n'
          'B=(6, 8)\n'
          '한 줄: B=2M−A',
      '① x: 8−2=6.\n'
          '② y: 10−2=8.\n'
          '③ B(6, 8). 중점 검산 (4, 5).',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          'A(−2, 1), B(4, k), 중점의 y가 5\n'
          'k=9\n'
          '한 줄: 한 좌표 공식만 쓴다',
      '유형3 · 미지 한 좌표.\n'
          '① (1+k)/2=5 → 1+k=10 → k=9.\n'
          '② x는 ( (−2)+4 )/2=1로 검산만 해.',
    ),
    d(
      '【6. 실수】\n'
          'B=M−A 로 쓰기\n'
          '한 식만 풀고 끝내기\n'
          '한 줄: 두 배 하고 빼기',
      'B=M−A이면 (4−2, 5−2)=(2, 3)이 되어 중점이 깨져. 4의 두 배 8에서 2를 빼야 6이야.',
    ),
    d(
      '【7. 다음】\n'
          '중점 역산 → 이 장\n'
          '다음: 수직선에서 비로 나누기(내분)',
      '중점은 정가운데야. 다음 단원에서는 1:2처럼 가운데가 아닌 비로 나눠. 수직선에서 칸을 세며 시작해.',
    ),
    d(
      '【8. 최종정리】\n2M = A+B,  B=2M−A\n한 좌표씩 일차로\na+b는 두 식을 더하기\nB=M−A 는 오답',
      '풀이 순서\n① 중점 공식의 양변에 2를 곱해.\n② 아는 좌표를 대입해.\n③ 한 좌표씩 풀어.\n④ 구한 점으로 다시 중점을 검산해.',
    ),
  ];

  static final p34 = <String>[
    d(
      '【1. 무게중심】\n'
          '중점: 두 점 ÷ 2\n'
          'G: 세 꼭짓점 ÷ 3\n'
          'G = ((x₁+x₂+x₃)/3, (y₁+y₂+y₃)/3)\n'
          '한 줄: 세 수를 더해 3으로',
      '삼각형의 균형점이야. 세 중선이 한 점에서 만나. 이 단원은 세 꼭짓점 좌표가 있을 때 G를 구할 때 써.',
    ),
    d(
      '【2. 왜 3으로 나누는가】\n'
          '세 꼭짓점에 같은 무게\n'
          '중선은 꼭짓점 쪽이 긴 2:1\n'
          '한 줄: 점이 세 개이면 분모는 3',
      '꼭짓점 A와 대변 중점 M을 2:1로 내분하면 G가 돼. 중점(÷2)과 혼동하지 마.',
    ),
    d(
      '【3. 예제】\n유형1\n'
          'A(0, 0), B(6, 0), C(0, 9)\n'
          'G(2, 3)\n'
          '한 줄: 합이 3의 배수이면 정수',
      '① x: (0+6+0)/3=2, y: (0+0+9)/3=3.\n'
          '② 오른쪽 도형 탭에서 G가 삼각형 안인지 봐.',
      'hgeo34_centroid',
    ),
    d(
      '【4. 역산】\n유형2\n'
          'G(2, 3), A(0, 0), B(6, 0)\n'
          'C의 x는?\n'
          '0\n'
          '한 줄: 3G = A+B+C',
      '① 0+6+x=6 → x=0.\n'
          '② y도 0+0+y=9 → y=9. C(0, 9).',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          'A(0, 0), B(6, 0), C(0, 6)\n'
          'G(2, 2), BC 중점 M(3, 3)\n'
          'AG:GM = 2:1\n'
          '한 줄: 꼭짓점 쪽이 2',
      '유형3 · 중선 비.\n'
          '① G=(0+6+0, 0+0+6)/3=(2, 2).\n'
          '② A(0,0)→G(2,2)→M(3,3)이 2:1이야. 1:2로 나누지 마.\n'
          '오른쪽 도형 탭의 점선이 중선, M이 대변 중점이야.',
      'hgeo34_median',
    ),
    d(
      '【6. 실수】\n'
          '2로 나누기(중점과 혼동)\n'
          '한 꼭짓점을 빠뜨리기\n'
          '한 줄: 세 점, 분모 3',
      '(0,0),(6,0),(0,9)를 2로 나누면 한 변의 중점에 가까워. 중점은 두 점, 무게중심은 세 점이야.',
    ),
    d(
      '【7. 다음】\n'
          '세 점 → G\n'
          '다음: G와 두 점 → 나머지 꼭짓점',
      'G와 두 꼭짓점을 알면 C=3G−A−B야. 중점의 2M−A와 같은 꼴이야.',
    ),
  ];

  static final p35 = <String>[
    d(
      '【1. 앞에서 이어서】\n'
          '앞: 세 점 → G\n'
          '지금: G와 두 점 → 나머지 꼭짓점\n'
          '3G = A+B+C,  C=3G−A−B\n'
          '한 줄: 세 배 하고 빼기',
      '이 단원은 무게중심이 조건으로 주어질 때 써. 한 좌표만 미지이면 그 좌표 식만 쓰면 돼.',
    ),
    d(
      '【2. 왜 3G인가】\n'
          'G=(A+B+C)/3 의 양변×3\n'
          '한 줄: 평균의 정의를 거꾸로',
      '중점의 2M=A+B와 같은 꼴이야. 계수는 점이 셋이므로 3이야.',
    ),
    d(
      '【3. 예제】\n유형1\n'
          'G(2, 3), A(0, 0), B(6, 0)\n'
          'C(0, 9)\n'
          '한 줄: 3G의 각 좌표가 세 점의 합',
      '① 3G=(6, 9).\n'
          '② C=(6, 9)−(0, 0)−(6, 0)=(0, 9).\n'
          '③ 검산 (0+6+0)/3=2, (0+0+9)/3=3.',
    ),
    d(
      '【4. 역산】\n유형2\n'
          'C(0, 9), A(0, 0), B(6, 0)\n'
          'G의 y는?\n'
          '3\n'
          '한 줄: 세 점의 평균이 G',
      '① y: (0+0+9)/3=3.\n'
          '② x도 (0+6+0)/3=2. G(2, 3).',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          'G는 중선을 꼭짓점 쪽에서\n'
          '몇 : 몇 으로 나누는가?\n'
          '앞의 수 2\n'
          '한 줄: 꼭짓점 : 중점 = 2 : 1',
      '유형3 · 중선 비.\n'
          '① AG:GM=2:1. 앞의 수(꼭짓점 쪽)는 2야.\n'
          '② 1:2로 나누면 중점 쪽에 너무 가까워.',
    ),
    d(
      '【6. 실수】\n'
          '2G로 계산 (중점 공식)\n'
          '한 좌표만 맞추고 끝내기\n'
          '한 줄: 계수는 3',
      '2G−A−B=(4,6)−(0,0)−(6,0)=(−2,6)은 C가 아니야. x와 y를 모두 구해.',
    ),
    d(
      '【7. 다음】\n'
          'G가 주어지고 꼭짓점이 비면 → 이 장\n'
          '다음: 중선 길이(파푸스)',
      '변의 길이만 있을 때 중선 길이는 파푸스(아폴로니오스) 공식으로 구해.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // 중선정리 · 좌표 넓이 (H-GEO-38, 71)
  // ═══════════════════════════════════════════════════════════

  static final p38 = <String>[
    d(
      '【1. 중선 길이】\n'
          '중선: 꼭짓점 → 대변 중점\n'
          'm_a² = (2b²+2c²−a²)/4\n'
          '한 줄: 두 변 제곱의 합에서 대변 제곱을 보정',
      '한 변의 중점과 맞은편 꼭짓점을 이은 선이 중선이야. 변의 길이만 있을 때 파푸스 공식으로 중선 길이를 구해.\n'
          'a는 중선이 그어지는 대변, b와 c는 그 꼭짓점에 붙은 두 변이야. 오른쪽 도형 탭에서 AM이 중선, M이 BC의 중점이야.',
      'hgeo38_median',
    ),
    d(
      '【2. 왜 이 공식인가】\n'
          'M = BC의 중점\n'
          'm_a² = AM²을 좌표로 전개\n'
          '한 줄: 중점을 찍고 거리 제곱을 푼다',
      'B(0,0), C(a,0), A는 위쪽이라고 두면 M은 (a/2, 0)이야. A에서 M까지 거리의 제곱을 풀면 (2b²+2c²−a²)/4가 돼.\n'
          '좌표가 없어도 세 변만 알면 돼. 오른쪽 도형 탭의 초록 반변이 a/2야.',
      'hgeo38_formula',
    ),
    d(
      '【3. 예제】\n유형1\n'
          'a=10, b=8, c=6\n'
          'm_a² = (2·64+2·36−100)/4 = 25\n'
          '한 줄: 대입 → 4로 나눈다',
      '① 2b²+2c²−a² = 128+72−100=100.\n'
          '② 100/4=25. 중선 길이의 제곱이 25야.\n'
          '③ 검산: 6-8-10은 직각이므로 빗변 중선은 5, 제곱은 25와 같아.',
    ),
    d(
      '【4. 역산】\n유형2\n'
          'b=8, c=6, m_a²=25\n'
          'a²은?\n'
          '100\n'
          '한 줄: 4m_a² = 2b²+2c²−a²',
      '① 4·25=100 = 2·64+2·36−a².\n'
          '② 100=128+72−a²=200−a².\n'
          '③ a²=100.',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          '빗변 중선 = 빗변/2 (직각만)\n'
          '빗변 10 → 중선 5\n'
          '유형4\n'
          'Σ m² = (3/4)(a²+b²+c²)\n'
          '6-8-10 → 150\n'
          '한 줄: 직각은 빗변만 /2, 합은 세 공식을 더함',
      '유형3 직각: 빗변에 그은 중선만 빗변의 절반이야. 짧은 변에 그은 중선은 5가 아니야.\n'
          '유형4 세 중선 제곱의 합: (3/4)·(36+64+100)=(3/4)·200=150.\n'
          '오른쪽 도형 탭은 빗변 중선이야.',
      'hgeo38_right',
    ),
    d(
      '【6. 실수】\n'
          '어느 변이 a인지 혼동\n'
          '2b²+2c²를 b²+c²로 쓰기\n'
          '짧은 변 중선을 빗변/2로\n'
          '한 줄: a는 중선의 대변',
      '3-4-5에서 빗변 5에 그은 중선만 2.5야. 변 3에 그은 중선에 같은 값을 쓰면 틀려.\n'
          '공식의 4로 나누기 전에 2를 빼먹으면 값이 작아져.',
    ),
    d(
      '【7. 다음】\n'
          '변만 있을 때 → 중선 공식\n'
          '다음: 좌표만 있을 때 삼각형 넓이',
      '변의 길이를 모를 때는 세 점 좌표로 넓이를 구해. 신발끈 또는 밑변×높이야.',
    ),
  ];

  static final p71 = <String>[
    d(
      '【1. 좌표 넓이】\n'
          'S = ½|x₁(y₂−y₃)+x₂(y₃−y₁)+x₃(y₁−y₂)|\n'
          '한 줄: 세 점을 한 바퀴 돌리고 절댓값',
      '세 꼭짓점 좌표만 있으면 넓이를 구할 수 있어. 변의 길이나 각을 몰라도 돼.\n'
          '점을 한 방향으로 적고, 나온 값의 절댓값을 취한 뒤 ½을 곱해. 오른쪽 도형 탭의 색 칠한 삼각형이 그 넓이야.',
      'hgeo71_area',
    ),
    d(
      '【2. 왜 ½와 절댓값인가】\n'
          '밑×높이는 평행사변형, 삼각형은 그 절반\n'
          '도는 방향에 따라 부호가 바뀜\n'
          '한 줄: 넓이는 양수, 한 직선이면 0',
      '한 변이 밑이면 높이는 그 변에서 맞은편 점까지야. 삼각형은 그 직사각형(또는 평행사변형)의 절반이라 ½이 붙어.\n'
          '점의 순서를 바꾸면 빼기의 앞뒤가 바뀌어 음수가 나올 수 있어. 그래서 절댓값을 붙여. 세 점이 한 직선 위면 높이가 0이라 넓이도 0이야.',
    ),
    d(
      '【3. 예제】\n유형1\n'
          '(0, 0), (6, 0), (0, 8)\n'
          '½·6·8=24\n'
          '신발끈도 24\n'
          '한 줄: 축에 붙으면 밑×높이가 빠르다',
      '① 밑변은 x축 위 6, 높이는 8 → ½·6·8=24.\n'
          '② 신발끈: ½|0(0−8)+6(8−0)+0(0−0)|=½·48=24.\n'
          '두 답이 같아야 해. 오른쪽 도형 탭에서 밑과 높이를 세어 봐.',
      'hgeo71_area',
    ),
    d(
      '【4. 역산】\n유형2\n'
          '넓이 24, 밑변 6\n'
          '높이는?\n'
          '8\n'
          '한 줄: 높이 = 2S / 밑변',
      '① ½·6·h=24 → 3h=24 → h=8.\n'
          '② 검산: 꼭짓점을 (0,0),(6,0),(0,8)로 두면 앞 예제와 같아.',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          '(0,0),(3,0),(0,1) → S=3/2\n'
          '유형4\n'
          '(0,0),(2,2),(4,4) → S=0\n'
          '한 줄: 분수여도 되고, 한 직선이면 0',
      '유형3 분수 넓이: 밑변 3, 높이 1 → ½·3·1=3/2. 정수 좌표라도 넓이는 분수일 수 있어.\n'
          '유형4 넓이 0: 세 점이 원점과 기울기 1인 한 직선 위야. 높이가 없어 삼각형이 아니야.\n'
          '오른쪽 도형 탭은 넓이 0인 세 점이야.',
      'hgeo71_zero',
    ),
    d(
      '【6. 실수】\n'
          '½를 빼먹기\n'
          '절댓값을 빼 음수를 넓이로\n'
          '한 직선 위를 넓이로 읽기\n'
          '한 줄: 마지막은 ½와 | |',
      '(0,0),(4,0),(2,0)은 모두 x축 위라 S=0이야. ½·4·0에서 0을 빼먹으면 다른 수가 돼.\n'
          '답이 3/2처럼 분수여도 틀리지 않았어.',
    ),
    d(
      '【7. 다음】\n'
          '좌표만 있으면 신발끈 또는 밑·높이\n'
          '다음: 점과 기울기로 직선의 식',
      '점을 이었으니 그 직선을 식으로 써. 점과 기울기, 두 점, 일반형이 이어져.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // 직선의 방정식 (H-GEO-55, 56, 57, 36, 37, 58, 59, 39)
  // ═══════════════════════════════════════════════════════════

  static final p55 = <String>[
    d(
      '【1. 점·기울기】\n'
          'y − y₁ = m(x − x₁)\n'
          '한 줄: 그 점을 지나며 기울기 m인 모든 점',
      '직선은 그 길을 지나는 점들의 규칙이야. 점 (x₁, y₁)과 기울기 m이 있으면 위 식이 그 직선이야.\n'
          '이 단원은 한 점과 기울기가 주어질 때 써.',
    ),
    d(
      '【2. 왜 이 식인가】\n'
          'm = (y−y₁)/(x−x₁)\n'
          '양변에 (x−x₁)을 곱한 것\n'
          '한 줄: 그 점을 기준으로 한 변화량의 비',
      '직선 위 임의의 점 (x, y)와 주어진 점의 세로 변화 / 가로 변화가 항상 m이야. 분모를 옮기면 점·기울기 형태가 돼.\n'
          'x=x₁이면 0=0이라 그 점 자신도 포함돼.',
    ),
    d(
      '【3. 예제】\n유형1\n'
          '점 (2, −1), m=−1/2\n'
          'y=−(1/2)x\n'
          '한 줄: 전개한 뒤 점을 넣어 검산',
      '① y−(−1)=−(1/2)(x−2).\n'
          '② y+1=−(1/2)x+1 → y=−(1/2)x.\n'
          '③ x=2를 넣으면 y=−1. 점이 맞아. 오른쪽 도형 탭에서 오른쪽으로 2, 아래로 1인지 봐.',
      'hgeo55_eq',
    ),
    d(
      '【4. 역산】\n유형2\n'
          'y=−(1/2)x 가 (2, k)를 지날 때 k는?\n'
          '−1\n'
          '한 줄: x를 식에 넣으면 y',
      '① x=2 → y=−(1/2)·2=−1.\n'
          '② k=−1. 앞 예제의 점이 다시 나와.',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          'm=0 → 수평 y=k\n'
          '점 (3, 5), m=0 → y=5\n'
          '유형4\n'
          '기울기 없음 → 수직 x=k\n'
          '점 (3, 5) 수직 → x=3\n'
          '한 줄: 수평·수직을 먼저 본다',
      '유형3 기울기 0: y가 변하지 않으므로 y=5야. 오른쪽 도형 탭의 가로선이야.\n'
          '유형4 기울기가 없으면 세로선이라 y=mx+b로 쓸 수 없어. 점 (3, 5)를 지나는 수직선은 x=3이야.',
      'hgeo55_horiz',
    ),
    d(
      '【6. 실수】\n'
          '빼는 수의 부호를 반대로\n'
          '점을 대입해 검산하지 않기\n'
          '수직선을 y=로 쓰기\n'
          '한 줄: y−y₁=m(x−x₁), 점은 검산',
      'y−2=3(x+1)은 점 (1,2)가 아니라 (−1,2)이야. 빼는 수가 그 점의 좌표야.\n'
          '만든 식에 주어진 점을 넣었을 때 등식이 성립해야 해.',
    ),
    d(
      '【7. 다음】\n'
          '점 + 기울기 → y=mx+b\n'
          '다음: 두 점만 있을 때',
      '두 점이 있으면 기울기를 먼저 구하고, 한 점을 식에 넣어. 수직·수평을 먼저 봐.',
    ),
  ];

  static final p56 = <String>[
    d(
      '【1. 두 점】\n'
          '앞: 점과 기울기 → 식\n'
          '지금: 두 점 → 기울기를 먼저\n'
          'm = (y₂−y₁)/(x₂−x₁)\n'
          '한 줄: 두 점이 있으면 기울기가 보인다',
      '기울기를 구한 뒤 한 점을 점·기울기 식에 넣어. 이 단원은 두 좌표만 주어질 때 써.\n'
          'x가 같으면 수직선, y가 같으면 수평선이야.',
    ),
    d(
      '【2. 왜 분자 y, 분모 x인가】\n'
          '기울기 = 세로 변화 / 가로 변화\n'
          '빼는 순서는 위아래 같게\n'
          '한 줄: 일차함수에서 배운 바로 그 비',
      '중등에서 배운 m=(y₂−y₁)/(x₂−x₁)과 같아. 두 점의 순서를 둘 다 바꾸면 부호가 두 번 바뀌어 결과가 같아.\n'
          '한쪽만 바꾸면 기울기 부호가 반대가 돼.',
    ),
    d(
      '【3. 예제】\n유형1\n'
          'A(1, 2), B(3, 6)\n'
          'm=2 → y=2x\n'
          '한 줄: 다른 점 (3,6)으로 검산',
      '① m=(6−2)/(3−1)=2.\n'
          '② 점 A: y−2=2(x−1) → y=2x.\n'
          '③ B 대입: 6=2·3. 성립해. 오른쪽 도형 탭의 직선이 두 점과 원점을 지나.',
      'hgeo56_two',
    ),
    d(
      '【4. 역산】\n유형2\n'
          'A(1, 2), B(3, 6)\n'
          '기울기만 물으면?\n'
          '2\n'
          '한 줄: 식을 안 써도 비는 같다',
      '① (6−2)/(3−1)=4/2=2.\n'
          '② 분자를 x차로 쓰면 1/2가 되어 점 B를 지나지 않아.',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          'y가 같음 → y=k\n'
          '유형4\n'
          'x가 같음 → x=k\n'
          '(2, 5)와 (2, −1) → x=2\n'
          '한 줄: 같은 문자가 같으면 그 축에 평행',
      '유형3 수평: y좌표가 같으면 y=그 값이야.\n'
          '유형4 수직: x좌표가 같으면 x=그 값이야. y=mx+b로 쓰지 마. 오른쪽 도형 탭이 수직선 x=2야.',
      'hgeo56_vert',
    ),
    d(
      '【6. 실수】\n'
          'Δx, Δy를 뒤집기\n'
          '수직선을 y=로 쓰기\n'
          '한 점만 지나게 쓰기\n'
          '한 줄: 분자는 y차, 두 점 모두 검산',
      'm=(3−1)/(6−2)=1/2는 분자를 x차로 쓴 것이야. (1,2),(3,6)의 기울기는 2야.\n'
          '기울기를 구한 뒤 잘못된 점을 넣으면 다른 평행선이 돼.',
    ),
    d(
      '【7. 다음】\n'
          '두 점 → m → 식, 두 점 검산\n'
          '다음: 일반형과 표준형 변환',
      '같은 직선을 ax+by+c=0 으로도 써. 형태를 바꾸면 기울기와 절편이 보여.',
    ),
  ];

  static final p57 = <String>[
    d(
      '【1. 형태 변환】\n'
          '기울기절편: y=mx+b\n'
          '일반형: ax+by+c=0\n'
          '절편형: x/a + y/b = 1\n'
          '한 줄: 같은 직선을 서로 바꿔 쓰기',
      '일반형을 y에 대해 풀면 기울기와 절편이 보여. 절편형은 x절편·y절편을 분모에 둔 꼴이야. 이 단원은 형태를 바꾸고 기울기를 읽을 때 써.',
    ),
    d(
      '【2. 변환 공식】\n'
          'ax+by+c=0 → y=−(a/b)x − c/b  (b≠0)\n'
          'm=−a/b,  y절편=−c/b\n'
          'x절편: y=0 → x=−c/a  (a≠0)\n'
          '한 줄: y로 나누면 m·절편, 축에 넣으면 절편',
      'b=0이면 x=상수, 수직선이라 기울기가 없어.\n'
          '거꾸로 y=mx+b → mx − y + b=0 이야.\n'
          'x절편은 y=0, y절편은 x=0을 넣어 구해.',
    ),
    d(
      '【3. 예제】\n유형1\n'
          '2x − y + 4 = 0\n'
          'y=2x+4\n'
          'm=2, b=4\n'
          '한 줄: 이항할 때 부호를 모두 바꾼다',
      '① −y=−2x−4.\n'
          '② 양변에 −1을 곱하면 y=2x+4.\n'
          '③ x=0이면 y=4이므로 y절편은 4야. 오른쪽 도형 탭의 한 직선이 두 꼴이야.',
      'hgeo57_same',
    ),
    d(
      '【4. 역산】\n유형2\n'
          'y=2x+4 을 일반형으로\n'
          '2x − y + 4 = 0\n'
          '한 줄: 모든 항을 왼쪽으로',
      '① 2x − y + 4 = 0.\n'
          '② 양변에 −1을 곱한 −2x+y−4=0 도 같은 직선이야.',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          'y=(1/2)x−3 → x−2y−6=0\n'
          '유형4\n'
          'x=3 → x−3=0\n'
          '유형5\n'
          '읽기: m=2, y절편 4, x절편 −2\n'
          '유형6\n'
          '3x+4y−12=0 → x/4 + y/3 = 1\n'
          '한 줄: 분모를 없애고, 축에 넣어 절편형',
      '유형3 분수 기울기: 양변에 2를 곱해 정수 계수로 맞춰.\n'
          '유형4 수직선: y=mx+b로 바꾸지 않아. x=3은 일반형 x−3=0이야.\n'
          '유형5 읽기: 2x−y+4=0 → y=2x+4 이므로 m=2, y절편 4.\n'
          'y=0이면 2x+4=0, x=−2이므로 x절편은 −2야.\n'
          '유형6 절편형: x절편 4, y절편 3이면 x/4 + y/3 = 1. 원점을 지나면 절편형이 없어.',
    ),
    d(
      '【6. 실수】\n'
          '이항할 때 부호\n'
          'b=0을 기울기형으로\n'
          'm=−a/b에서 부호 누락\n'
          '한 줄: y의 계수 부호를 먼저',
      '2x−y+4=0을 y=−2x+4로 읽으면 기울기 부호가 반대야. −y=−2x−4이므로 y=2x+4야.\n'
          'x=k는 1·x+0·y−k=0이야.',
    ),
    d(
      '【7. 다음】\n'
          '형태 변환은 이항, m=−a/b\n'
          '다음: 수직 기울기',
      '평행은 기울기가 같고, 수직은 곱이 −1이야. 수직선·수평선 쌍은 예외야.',
    ),
  ];

  static final p36 = <String>[
    d(
      '【1. 수직 기울기】\n'
          'm₁ · m₂ = −1\n'
          'm₂ = −1/m₁\n'
          '한 줄: 뒤집고 부호를 바꾼다',
      '급한 길에 직각인 길은 눕고 부호가 반대야. m=2이면 수직은 −1/2, m=−1/3이면 수직은 3이야.\n'
          '이 단원은 수직인 기울기만 물을 때 써. 식까지 쓰는 것은 다음이야.',
    ),
    d(
      '【2. 왜 곱이 −1인가】\n'
          '기울기 m = 가로 1에 세로 m\n'
          '한 줄: 가파름이 뒤집히고 방향이 반대',
      '가로로 1칸 갈 때 세로로 m칸 가는 길이 기울기 m이야. 여기에 직각인 길은 가로·세로가 뒤바뀌고 한 쪽이 내려가.\n'
          '그래서 역수와 마이너스를 둘 다 해. 역수만 하거나 부호만 바꾸면 곱이 −1이 아니야. 오른쪽 도형 탭에서 가파른 선과 눕힌 선을 봐.',
      'hgeo36_perp',
    ),
    d(
      '【3. 예제】\n유형1\n'
          'm=2 → −1/2\n'
          'm=−1/3 → 3\n'
          'm=3/4 → −4/3\n'
          '한 줄: 검산은 곱이 −1',
      '① 3/4를 뒤집으면 4/3, 부호를 바꾸면 −4/3.\n'
          '② (3/4)×(−4/3)=−1. 맞아.\n'
          '③ 음수 기울기의 수직은 양수야. 우하향에 직각인 길은 우상향이야.',
    ),
    d(
      '【4. 역산】\n유형2\n'
          '수직인 기울기가 −1/2일 때\n'
          '원래 기울기는?\n'
          '2\n'
          '한 줄: 같은 공식, 출발만 반대',
      '① m₂=−1/m₁ 이므로 m₁=−1/m₂.\n'
          '② −1/(−1/2)=2.\n'
          '③ 검산: 2×(−1/2)=−1.',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          'y=2x+1 → 수직 기울기 −1/2\n'
          '유형4\n'
          '수평(m=0) ⊥ 수직선(기울기 없음)\n'
          'y=3 과 x=−1\n'
          '한 줄: 식에서 읽고, 예외는 곱 공식 밖',
      '유형3 식에서 읽기: y=2x+1의 수직 기울기는 −1/2야. 절편은 여기서 쓰지 않아.\n'
          '유형4 예외: 수직선은 기울기가 없어 곱 공식을 못 써. 수평이면 수직선, 수직선이면 수평이야. x=−1에 수직인 직선은 y=상수야. 오른쪽 도형 탭의 세로선이 x=−1이야.',
      'hgeo36_hv',
    ),
    d(
      '【6. 실수】\n'
          '역수만 하고 부호를 안 바꿈\n'
          '부호만 바꾸고 역수를 안 함\n'
          '2의 수직을 −2로\n'
          '한 줄: 둘 다 해야 곱이 −1',
      '2×(−1/2)=−1, 2×(−2)=−4. −2는 수직이 아니야. 평행은 기울기 2 그대로야.',
    ),
    d(
      '【7. 다음】\n'
          '곱 −1 → 수직, 예외는 수평·수직선\n'
          '다음: 점을 지나는 수직선 식',
      '기울기를 구했으면 점·기울기 형태로 식을 써. 절편은 원래 직선의 것을 그대로 쓰면 안 돼.',
    ),
  ];

  static final p37 = <String>[
    d(
      '【1. 점을 지나는 수직선】\n'
          '앞: 수직 기울기 m₂=−1/m₁\n'
          '지금: 그 기울기로 점을 지나는 식\n'
          '① m₁  ② m₂=−1/m₁  ③ y−y₁=m₂(x−x₁)\n'
          '한 줄: 기울기를 바꾼 뒤 점을 대입',
      '주어진 직선에 직각이고 점 P를 지나는 직선을 찾아. 기울기만 구하고 끝내지 않아.',
    ),
    d(
      '【2. 왜 절편을 다시 구하는가】\n'
          '기울기가 바뀌면 다른 직선\n'
          '원래 b를 쓰면 P를 안 지날 수 있음\n'
          '한 줄: 점은 같고 기울기만 바꾼다',
      '같은 절편을 두면 두 직선이 y축에서 만나. 주어진 점 P와는 다를 수 있어.\n'
          '반드시 P를 넣어 b를 다시 구해.',
    ),
    d(
      '【3. 예제】\n유형1\n'
          'ℓ: y=2x+1, P(4, 3)\n'
          'y=−(1/2)x+5\n'
          '한 줄: 곱 −1, 점 통과를 검산',
      '① m₁=2 → m₂=−1/2.\n'
          '② 3=−(1/2)·4+b → b=5.\n'
          '③ 2·(−1/2)=−1, x=4일 때 y=3. 오른쪽 도형 탭에서 P가 두 직선 위에 있는지 봐.',
      'hgeo37_eq',
    ),
    d(
      '【4. 역산】\n유형2\n'
          'ℓ: y=2x+1, P(4, 3)\n'
          '수직선의 y절편은?\n'
          '5\n'
          '한 줄: 식을 다 쓰지 않고 b만',
      '① 수직 기울기 −1/2.\n'
          '② 3=−2+b → b=5.',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          'ℓ이 수평 y=k → 수직선 x=x_P\n'
          'y=3, P(4, −1) → x=4\n'
          '유형4\n'
          'ℓ이 수직 x=k → 수평선 y=y_P\n'
          '한 줄: 예외는 곱 공식 없이 바로',
      '유형3 수평에 수직: y=mx+b로 쓰지 않아. 점의 x좌표가 그대로 수직선이야.\n'
          '유형4 수직에 수직: x=2와 P(5, 7)이면 y=7이야. 오른쪽 도형 탭이 x=4야.',
      'hgeo37_hv',
    ),
    d(
      '【6. 실수】\n'
          '평행 기울기를 그대로\n'
          '원래 직선의 b를 씀\n'
          '한 줄: 기울기가 바뀌면 절편도 다시',
      'y=−(1/2)x+1은 점 (4, 3)을 지나지 않아. x=4일 때 −2+1=−1이야.\n'
          '평행선은 기울기를 유지하고 점을 대입해. 다음에서 비교해.',
    ),
    d(
      '【7. 다음】\n'
          '수직 m → 점 대입 → 검산\n'
          '다음: 두 직선의 교점',
      '두 식을 연립하면 만나는 점이 나와. 수선의 발도 그 교점이야.',
    ),
  ];

  static final p58 = <String>[
    d(
      '【1. 두 직선의 교점】\n'
          '연립의 해 = 두 식을 동시에 만족하는 점\n'
          '한 줄: 두 길에 같이 있는 주소',
      '대입법이나 가감법으로 풀어. 기울기가 같고 절편이 다르면 평행이라 해가 없어. 같은 식이면 일치하여 해가 무한해.',
    ),
    d(
      '【2. 왜 연립인가】\n'
          '한 식 = 그 직선 위의 모든 점\n'
          '두 식 = 공통인 점만\n'
          '한 줄: 한 식만 맞으면 다른 길 위에 없다',
      'y=2x+1 위의 점은 많아. 그중 y=−x+7도 되는 점만 교점이야.',
    ),
    d(
      '【3. 예제】\n유형1\n'
          'y=2x+1, y=−x+7\n'
          'x=2, y=5\n'
          '한 줄: 대입 후 두 식에 검산',
      '① 2x+1=−x+7 → 3x=6 → x=2.\n'
          '② y=2·2+1=5. 둘째 식 −2+7=5.\n'
          '③ 교점은 (2, 5)이야. 퀴즈에서는 x좌표만 묻는 경우가 많아. 오른쪽 도형 탭에서 두 선이 만나는 칸을 봐.',
      'hgeo58_cross',
    ),
    d(
      '【4. 역산】\n유형2\n'
          'y=2x+k 와 y=−x+7\n'
          '교점의 x가 2일 때 k는?\n'
          '1\n'
          '한 줄: 교점을 한 식에 넣으면 k',
      '① x=2를 둘째 식에 넣으면 y=5.\n'
          '② 5=2·2+k → k=1.',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          'm 같고 b 다름 → 교점 없음(평행)\n'
          '유형4\n'
          '두 식이 상수배 → 무한(일치)\n'
          '한 줄: 먼저 기울기(또는 계수비)를 본다',
      '유형3 평행: y=2x+1과 y=2x−3. 풀면 0=4처럼 모순이 나와. 원점이 답이 아니야.\n'
          '유형4 일치: 2x−y+4=0과 4x−2y+8=0은 같은 직선이야. 오른쪽 도형 탭은 평행이야.',
      'hgeo58_para',
    ),
    d(
      '【6. 실수】\n'
          '한 식만 만족하는 점\n'
          '평행을 (0, 0)으로\n'
          '한 줄: 두 식에 모두 대입',
      '평행은 만나지 않아. 원점이 특별한 이유는 없어.',
    ),
    d(
      '【7. 다음】\n'
          '연립 → 교점, 평행은 없음, 일치는 무한\n'
          '다음: 평행·수직 종합',
      '기울기를 비교하면 관계가 바로 보여. 판정과 식 쓰기를 한자리에 모아.',
    ),
  ];

  static final p59 = <String>[
    d(
      '【1. 평행·수직 종합】\n'
          '평행: m₁=m₂ (다른 위치)\n'
          '수직: m₁m₂=−1\n'
          '한 줄: 관계를 고른 뒤 점을 대입해 식',
      '평행이면 기울기를 그대로 두고 점을 대입해. 수직이면 기울기를 −1/m으로 바꾼 뒤 점을 대입해.\n'
          '이 단원은 두 유형을 한 문제에서 구분할 때 써.',
    ),
    d(
      '【2. 판정 순서】\n'
          '① 두 기울기를 읽는다\n'
          '② 같은가? 곱이 −1인가?\n'
          '③ 수평·수직선 예외\n'
          '한 줄: 먼저 관계, 다음에 식',
      '일반형이면 m=−a/b로 바꿔. a:b:c가 같으면 일치, a:b만 같고 상수항이 다르면 평행이야.',
    ),
    d(
      '【3. 예제】\n유형1\n'
          'y=2x+1 과 평행, (0, 4)\n'
          '→ y=2x+4\n'
          '한 줄: 기울기 유지, 절편만 점으로',
      '① m=2를 유지해.\n'
          '② 점이 (0, 4)이므로 y절편 4.\n'
          '③ 원래 식과 달라(일치가 아님). 오른쪽 도형 탭의 두 가로 기울기가 같아.',
      'hgeo59_para',
    ),
    d(
      '【4. 역산】\n유형2\n'
          '같은 점 (0, 4), 수직\n'
          'm=−1/2, y절편은?\n'
          '4\n'
          '한 줄: 기울기만 뒤집고 같은 점',
      '① 2의 수직은 −1/2.\n'
          '② 점이 y축 위라 절편이 4 그대로야. 식은 y=−(1/2)x+4.',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          '같은 식 = 일치 (평행이 아님)\n'
          '유형4\n'
          'y=3 ⊥ x=2 (곱 공식 밖)\n'
          '한 줄: 절편까지 같으면 같은 길',
      '유형3 일치: y=2x+1과 평행이면서 (0, 1)을 지나면 원래 직선이야.\n'
          '유형4 수평·수직선: 곱 −1로 확인하지 않아. y=3과 x=2는 수직이야.\n'
          '유형5 수직 식: 같은 점 (0, 4)에서 수직이면 y=−(1/2)x+4. 오른쪽 도형 탭이야.',
      'hgeo59_perp',
    ),
    d(
      '【6. 실수】\n'
          '평행과 수직을 바꿔 쓰기\n'
          '절편까지 같게 해서 일치\n'
          '한 줄: 수직을 묻는데 기울기를 유지하면 평행',
      'y=2x+4는 평행선이야. 같은 식이 되면 평행이 아니라 같은 직선이야.',
    ),
    d(
      '【7. 다음】\n'
          '관계 판정 + 식 작성 + 일치 제외\n'
          '다음: 점과 직선 사이 거리',
      '점에서 직선까지 최단은 수선의 길이야. 공식으로 한 번에 구해.',
    ),
  ];

  static final p39 = <String>[
    d(
      '【1. 점과 직선 사이 거리】\n'
          '최단은 수선\n'
          'd = |ax₀+by₀+c| / √(a²+b²)\n'
          '한 줄: 비스듬히 가면 더 길다',
      '길을 따라 가면 더 멀어. 수직으로 내려야 최단이야. 공식은 그 수선 길이를 좌표로 계산한 것이야.\n'
          '이 단원은 점에서 직선까지 거리를 바로 구할 때 써. 오른쪽 도형 탭의 세로 수선이 그 길이야.',
      'hgeo39_far',
    ),
    d(
      '【2. 왜 이 공식인가】\n'
          '직선을 ax+by+c=0 으로\n'
          '점에 넣어 본 값의 절댓값 / √(a²+b²)\n'
          '한 줄: 대입 · 절댓값 · 나누기',
      '직선 위 점에서는 ax+by+c=0이야. 벗어나면 이 값이 커져. 그 절댓값을 √(a²+b²)로 나누면 칸 수가 돼.\n'
          '양변을 몇 배 해도 분자와 분모가 같이 커져 거리는 같아.',
    ),
    d(
      '【3. 예제】\n유형1\n'
          '3x+4y−10=0, P(1, 1)\n'
          'd=3/5\n'
          '한 줄: 3-4-5가 분모에 보이는 이유',
      '① 이미 일반형.\n'
          '② 분자 |3+4−10|=3.\n'
          '③ 분모 √(9+16)=5. d=3/5.\n'
          '오른쪽 도형 탭에서 P와 직선 사이 칸을 가늠해 봐.',
      'hgeo39_dist',
    ),
    d(
      '【4. 역산】\n유형2\n'
          'd=0 → 점이 직선 위\n'
          'x+y+c=0, P(1, 1), d=0일 때 c는?\n'
          '−2\n'
          '한 줄: 분자가 0이면 그 길 위에 있다',
      '① |1+1+c|=0 → c=−2.\n'
          '② 검산: 1+1−2=0.',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          'y=2x+1, P(0,0) → √5/5\n'
          '유형4\n'
          'x=4, P(5, 2) → 1\n'
          '유형5\n'
          '점 (k, 0), x+y−6=0, d=√2, k>6\n'
          'k=8\n'
          '유형6\n'
          '3x+4y−5=0 과 3x+4y−15=0 → 2\n'
          '유형7\n'
          '3x+4y−10=0, P(5, 5) → 발 (2, 1)\n'
          '한 줄: 평행은 |c차|/분모, 발은 수선 교점',
      '유형3 기울기형: 2x−y+1=0, d=|1|/√5=√5/5. 분모를 유리화해. y=mx+b를 그대로 넣으면 계수가 빠져.\n'
          '유형4 수평·수직: x=4와 P(5, 2)면 거리는 |5−4|=1이야.\n'
          '유형5 미지 좌표: |k−6|/√2=√2 → |k−6|=2. k>6이므로 k=8이야. k=4는 반대쪽이야.\n'
          '유형6 두 평행선: 같은 a,b이면 |c₁−c₂|/√(a²+b²). |−5−(−15)|/5=2.\n'
          '유형7 수선의 발: P에서 직선에 수직인 직선과의 교점. (5, 5)→(2, 1).',
    ),
    d(
      '【6. 실수】\n'
          '일반형으로 안 고침\n'
          '절댓값·분모를 빼먹기\n'
          '한 줄: y=2x+1을 |1|/1로 쓰면 안 됨',
      '√4, √9는 2, 3으로 써. 답을 √25/5로 남기지 마.\n'
          '1/√5는 √5/5로 유리화해.',
    ),
    d(
      '【7. 다음】\n'
          '일반형 → |대입|/√(a²+b²)\n'
          '다음: 원의 방정식',
      '원도 한 점까지 거리가 일정한 자취야. 거리 공식이 원의 표준형으로 이어져.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // 원의 방정식 (H-GEO-40 ~ 43)
  // ═══════════════════════════════════════════════════════════

  static final p40 = <String>[
    d(
      '【1. 원의 표준형】\n'
          '(x−a)²+(y−b)² = r²\n'
          '한 줄: 한 점(중심)에서 같은 거리의 자취',
      '나침반으로 돌린 자취야. 식은 “중심까지 거리 = r”을 피타고라스로 쓴 것이야.\n'
          '이 단원은 표준형을 보고 중심과 반지름을 읽을 때 써. 오른쪽 도형 탭의 노란 점이 중심이야.',
      'hgeo40_std',
    ),
    d(
      '【2. 왜 부호가 반대인가】\n'
          '표준형은 (x−중심x)\n'
          '(x+3)=x−(−3)\n'
          '한 줄: 괄호 안을 빼기 형태로 되돌린다',
      '원점 중심은 x²+y²=r²이야. 중심이 오른쪽으로 a만큼 가면 x 자리에 (x−a)가 남아.\n'
          '왼쪽으로 3이면 중심 x=−3이고, 식에는 (x+3)이 보여. 보이는 부호를 그대로 중심으로 적으면 반대쪽으로 가.',
    ),
    d(
      '【3. 예제】\n유형1\n'
          '(x−1)²+(y+2)²=25\n'
          '중심 (1, −2), r=5\n'
          '한 줄: y+2 = y−(−2), 우변은 r²',
      '① x−1 → 중심 x=1.\n'
          '② y+2 → 중심 y=−2.\n'
          '③ 25=5² → r=5. √16을 근호로 남기지 않아.',
    ),
    d(
      '【4. 역산】\n유형2\n'
          '(x+3)²+(y−1)²=16\n'
          '중심의 x는?\n'
          '−3\n'
          '한 줄: +3은 −(−3)',
      '① (x+3)=x−(−3)이므로 x좌표는 −3이야.\n'
          '② y−1이므로 y좌표는 1, r=4. 중심 전체를 쓰게 하지 않고 x만 확인해.',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          '원점 중심: x²+y²=r²\n'
          '우변 8 → r=2√2\n'
          '한 줄: r²과 r을 섞지 않는다',
      '유형3 원점: 괄호가 없으면 중심 (0, 0)이야.\n'
          '유형4 근호: √8=2√2. √4는 2야. 우변 16을 r=16으로 읽지 마.',
    ),
    d(
      '【6. 실수】\n'
          '중심 부호를 그대로\n'
          'r²을 r로\n'
          '한 줄: (x+3)의 중심은 −3, 우변은 r²',
      '(x+3)²+(y−1)²=16의 중심을 (3, −1)로 쓰면 반대 사분면이야.',
    ),
    d(
      '【7. 다음】\n'
          '괄호 부호 반대 = 중심, 우변 = r²\n'
          '다음: 중심·r로 식 쓰기',
      '읽기의 반대가 쓰기야. 중심의 부호와 우변 r²만 조심하면 돼.',
    ),
  ];

  static final p41 = <String>[
    d(
      '【1. 중심·r로 식 쓰기】\n'
          '앞: 식을 읽고 중심·r\n'
          '지금: 중심·r을 주고 식\n'
          '(x−a)²+(y−b)²=r²\n'
          '한 줄: 부호와 r²만 조심',
      '중심 (1, −2), r=5 → (x−1)²+(y+2)²=25. y−(−2)=y+2 이야.\n'
          '이 단원은 중심과 반지름(또는 지나는 점)이 있을 때 써.',
    ),
    d(
      '【2. 원점을 지날 때】\n'
          '원점 통과: r²=a²+b²\n'
          '한 줄: 중심과 원점의 거리가 r',
      '중심 (3, 4)가 원점을 지나면 r=5야. 3-4-5야. a+b=7이 아니야.\n'
          '오른쪽 도형 탭에서 원점이 원 위에 있는지 봐.',
      'hgeo41_origin',
    ),
    d(
      '【3. 예제】\n유형1\n'
          '중심 (1, −2), r=5\n'
          '(x−1)²+(y+2)²=25\n'
          '한 줄: 우변은 r², y+2=y−(−2)',
      '① (x−1), y−(−2)=y+2.\n'
          '② 우변 5²=25.\n'
          '③ 우변에 5를 쓰지 않아. 오른쪽 도형 탭의 중심이 (1, −2)이야.',
      'hgeo41_write',
    ),
    d(
      '【4. 역산】\n유형2\n'
          '중심 (3, 4), 원점 통과\n'
          'r은?\n'
          '5\n'
          '한 줄: r=√(a²+b²)',
      '① 3²+4²=25.\n'
          '② r=5. 우변에 5를 쓰지 않아.',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          '중심 (4, 0), 점 (1, 0) → (x−4)²+y²=9\n'
          '유형4\n'
          '중심 (3, −4), 원점 통과 → (x−3)²+(y+4)²=25\n'
          '한 줄: 지나는 점까지가 r, 원점이면 a²+b²',
      '유형3 축 위의 점: r=|4−1|=3, 우변 9.\n'
          '유형4 원점 통과: r=√(9+16)=5, 우변 25. (0,0)을 넣으면 9+16=25.\n'
          '일반 점: 중심 (1, 2), 점 (4, 6)이면 3-4-5로 r=5야.',
    ),
    d(
      '【6. 실수】\n'
          'r를 그대로 우변에\n'
          '원점 통과를 r=a+b로\n'
          '한 줄: 우변은 r², 원점은 피타고라스',
      'r=5인데 우변 5, 또는 3+4=7을 r로 쓰면 원이 원점을 지나지 않아.',
    ),
    d(
      '【7. 다음】\n'
          '쓰기 후 한 점 대입 검산\n'
          '다음: 전개형 → 표준형',
      '전개된 x²+y²+Dx+Ey+F=0 을 완전제곱으로 되돌리면 중심과 r이 다시 보여.',
    ),
  ];

  static final p42 = <String>[
    d(
      '【1. 전개형 → 표준형】\n'
          'x²+y²+Dx+Ey+F=0\n'
          '한 줄: 반을 제곱해 더하고 뺀다',
      'x²+Dx → (x+D/2)²−(D/2)². y도 같아. 상수항을 우변으로 모아 r²을 만들어.\n'
          '이 단원은 전개된 식에서 중심·r을 읽을 때 써.',
    ),
    d(
      '【2. 왜 반을 제곱하는가】\n'
          '(x+p)² = x²+2px+p²\n'
          '2p=D → p=D/2\n'
          '한 줄: −4x의 반은 −2, 중심 x는 +2',
      '−4x의 반은 −2, 제곱 4를 더해야 (x−2)²가 돼. 더한 4는 우변에서 빼 줘.\n'
          '오른쪽 도형 탭의 중심이 (2, −3)이야.',
      'hgeo42_exp',
    ),
    d(
      '【3. 예제】\n유형1\n'
          'x²+y²−4x+6y−3=0\n'
          '(x−2)²+(y+3)²=16\n'
          '중심 (2, −3), r=4\n'
          '한 줄: 더한 제곱을 우변으로',
      '① x: −4의 반 −2 → (x−2)²−4.\n'
          '② y: +6의 반 +3 → (y+3)²−9.\n'
          '③ −4−9−3=−16 → 우변 16. r=4.',
    ),
    d(
      '【4. 역산】\n유형2\n'
          'x²+y²−6x−8y=0\n'
          'r은?\n'
          '5\n'
          '한 줄: F=0이면 원점 통과, r=√(a²+b²)',
      '① 상수항이 0이므로 원점을 지나.\n'
          '② (x−3)²+(y−4)²=9+16=25 → r=5.',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          'F=0 → 원점 통과\n'
          '완전제곱 후 우변 >0 이어야 원\n'
          '한 줄: 우변이 0이면 한 점, 음수면 원 아님',
      '유형3 원점: F=0만 봐도 원점 통과야.\n'
          '유형4 우변: 다음 단원에서 k가 우변을 밀어 r²=ρ−k가 돼.',
    ),
    d(
      '【6. 실수】\n'
          '−4x의 반을 +2로\n'
          '상수 −3을 빼먹기\n'
          '한 줄: 반의 부호와 우변 상수를 모두',
      '−4x의 반은 −2야. +2로 보면 중심이 반대야. 상수를 빼먹으면 우변 16이 13이 돼.',
    ),
    d(
      '【7. 다음】\n'
          '완전제곱 → 중심·r, r²>0\n'
          '다음: 원 조건 k, 넓이',
      '미지 상수 k가 있으면 우변이 ρ−k야. 원이 되려면 이 값이 양수여야 해.',
    ),
  ];

  static final p43 = <String>[
    d(
      '【1. 원이 될 조건】\n'
          '완전제곱 후 r²=ρ−k\n'
          '원 ⇔ r²>0 ⇔ k<ρ\n'
          '한 줄: k가 커지면 원이 오그라든다',
      'x²+y²−6x+4y+k=0 → (x−3)²+(y+2)²=13−k.\n'
          '원이려면 k<13. 정수 k의 최댓값은 12야. 오른쪽 도형 탭은 같은 중심에서 r만 바뀌는 동심원이야.',
      'hgeo43_k',
    ),
    d(
      '【2. 왜 중심은 그대로인가】\n'
          '일차항이 중심을 정함\n'
          'k는 상수항만 움직임\n'
          '한 줄: 중심은 그대로, 반지름만 변한다',
      'k=ρ이면 한 점, k>ρ이면 실수 점이 없어. 한 점은 보통 원에서 제외해.',
    ),
    d(
      '【3. 예제】\n유형1\n'
          'k<13, 최대 정수 12\n'
          'k=4 → r=3, 넓이 9π\n'
          '한 줄: 넓이 = πr² = π(ρ−k)',
      '① 중심 (3, −2), ρ=13.\n'
          '② k=4이면 r²=9, r=3, 넓이 9π.\n'
          '③ πr을 넓이로 쓰지 마.',
    ),
    d(
      '【4. 역산】\n유형2\n'
          'r=3일 때 k는?\n'
          '4\n'
          '한 줄: ρ−k=r²',
      '① 13−k=9 → k=4.\n'
          '② 검산: 넓이 9π.',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          '원이 될 k: k<ρ (한 점 k=ρ 제외)\n'
          '넓이: π(ρ−k), r을 안 구해도 됨\n'
          '한 줄: k=13은 한 점이지 원이 아님',
      '유형3 조건: k<13. k≤13은 한 점을 포함하므로 원이 아니야.\n'
          '유형4 넓이: r²=9이면 9π. √9를 남기지 않아.',
    ),
    d(
      '【6. 실수】\n'
          'k≤ρ를 원으로\n'
          '넓이 πr, 또는 r²만\n'
          '한 줄: 원은 k<ρ, 넓이는 πr²',
      'k=13이면 r=0, 넓이는 0이지 원이 아니야. 최대 정수 k는 12야.',
    ),
    d(
      '【7. 다음】\n'
          'r²=ρ−k>0 → r, πr²\n'
          '다음: 원과 직선의 위치',
      '중심·r을 읽은 뒤, 중심에서 직선까지 거리 d와 r을 비교하면 만남의 개수가 돼.',
    ),
  ];
  // ═══════════════════════════════════════════════════════════
  // 원의 접선 (H-GEO-49)
  // ═══════════════════════════════════════════════════════════

  static final p49 = <String>[
    d(
      '【1. 원의 접선】\n'
          '접선: 원과 한 점에서만 만남\n'
          '① 기울기 m: y=mx±r√(1+m²)\n'
          '② 원 위 점: x₁x+y₁y=r²\n'
          '한 줄: 무엇을 줬는지 보고 식을 고른다',
      '중심에서 접점까지가 반지름이고, 이 반지름과 접선은 직각이야.\n'
          '기울기만 있으면 ①, 접점이 원 위에 있으면 ②이야. 오른쪽 도형 탭은 원 위 점 (3,4)에서의 접선이야.',
      'hgeo49_on',
    ),
    d(
      '【2. 왜 거리 = r인가】\n'
          '중심까지 거리 d가 r과 같으면 한 점\n'
          'y=mx+c → |c|/√(1+m²)=r\n'
          '한 줄: 앞 단원 위치 관계의 접함',
      '분모 √(1+m²)는 점-직선 거리 공식에서 와. 양변을 제곱하면 c²=r²(1+m²)이야.',
    ),
    d(
      '【3. 예제】\n유형1\n'
          '원 x²+y²=25, 점 (3, 4)\n'
          '3x+4y=25\n'
          '한 줄: 원 위이면 x₁x+y₁y=r²',
      '① 9+16=25이므로 점이 원 위야.\n'
          '② 접선은 3x+4y=25.\n'
          '③ 검산: 중심까지 거리 |−25|/5=5=r.',
    ),
    d(
      '【4. 역산】\n유형2\n'
          '원 x²+y²=r², 접선 3x+4y=25\n'
          'r은?\n'
          '5\n'
          '한 줄: 접하면 d=r',
      '① 중심 (0,0)에서 직선까지 |−25|/5=5.\n'
          '② r=5.',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          '기울기 m=1, x²+y²=2 → y=x±2\n'
          '유형4\n'
          '원 밖 (5,0), r=3 → y=±(3/4)(x−5)\n'
          '유형5\n'
          '(x−1)²+(y−2)²=25, (4,6) → 3x+4y=36\n'
          '유형6\n'
          'x²+y²=8, m=1, (0,4) → y=x+4\n'
          '유형7\n'
          'x²+y²=4, y=x+k 접함 → k²=8\n'
          '한 줄: 무엇을 줬는지 보고 식을 고른다',
      '유형3 기울기: y=mx±r√(1+m²). √2·√2=2이므로 y=x±2.\n'
          '유형4 원 밖: d=r이 되게 m을 구해. 수직 접선 x=상수도 놓치지 마.\n'
          '유형5 중심≠원점: (x−a)(x₁−a)+(y−b)(y₁−b)=r². (x−1)·3+(y−2)·4=25 → 3x+4y=36. 오른쪽 도형 탭이야.\n'
          '유형6 점+기울기: y=x±4 중 (0,4)를 지나는 쪽 y=x+4.\n'
          '유형7 접할 때 k²=r²(1+m²)=4·2=8. 밖의 점에서 m=±1이면 두 접선이 수직(90°)이야.',
      'hgeo49_off',
    ),
    d(
      '【6. 실수】\n'
          '원 밖 점에 원 위 공식을 그대로\n'
          '중심이 (0,0)이 아닌데 원점 공식\n'
          '한 줄: 점이 원 위인지 먼저',
      '원 위가 아니면 x₁x+y₁y=r²는 접선이 아니야. 중심 (a,b)이면 (x−a)(x₁−a)+(y−b)(y₁−b)=r²이야.',
    ),
    d(
      '【7. 다음】\n'
          '식은 이 장, 길이는 다음\n'
          '다음: 접선의 길이',
      '외부 점에서 접점까지 길이는 √(d²−r²)이야. 식을 안 써도 돼.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // 원과 직선 (H-GEO-44 위치 · H-GEO-45 교점)
  // ═══════════════════════════════════════════════════════════

  static final p44 = <String>[
    d(
      '【1. 원과 직선의 위치】\n'
          'd = 중심에서 직선까지 거리\n'
          'd>r 없음, d=r 접함, d<r 두 점\n'
          '한 줄: d와 r만 비교하면 개수가 정해진다',
      '교점의 좌표는 다음 단원이야. 지금은 개수 0·1·2만 말해.\n'
          '오른쪽 도형 탭은 d=r인 접선이야.',
      'hgeo44_touch',
    ),
    d(
      '【2. 왜 거리로 판별하는가】\n'
          '중심에서 직선까지 가장 가까운 점이 수선의 발\n'
          '한 줄: 그 길이가 r보다 크면 원이 길에 닿지 못한다',
      'd=r이면 수선의 발이 원 위라 한 점에서만 만나. d<r이면 직선이 원을 가로질러.\n'
          '직선이 원 안에 들어가는 일은 없어. 직선은 무한히 길어.',
    ),
    d(
      '【3. 예제】\n유형1\n'
          '원 x²+y²=25, ℓ: 3x+4y−25=0\n'
          'd=5=r → 접함, 교점 1개\n'
          '한 줄: 3-4-5 분모가 그대로 r',
      '① 중심 (0,0), r=5.\n'
          '② |−25|/5=5.\n'
          '③ d=r이므로 한 점이야. 접점 좌표는 다음 단원에서 구해.',
    ),
    d(
      '【4. 역산】\n유형2\n'
          '원 x²+y²=25, 3x+4y+c=0이 접할 때 |c|는?\n'
          '25\n'
          '한 줄: d=r → |c|/5=5',
      '① |c|/5=5 → |c|=25.\n'
          '② c=25 또는 −25. 앞 예제는 c=−25야.',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          '3x+4y−15=0 → d=3<5, 교점 2개\n'
          'x=4, x²+y²=9 → d=4>3, 0개\n'
          'x=3, x²+y²=9 → 접함\n'
          '한 줄: 축에 평행하면 d는 |차|',
      '유형3 할선: 오른쪽 도형 탭은 d<r이야.\n'
          '유형4 수직선·수평선: x=k이면 중심의 x와 k의 절댓값이 d야.',
      'hgeo44_two',
    ),
    d(
      '【6. 실수】\n'
          '분모를 a+b로\n'
          'd와 r²를 비교\n'
          '한 줄: 분모 √(a²+b²), 비교는 r',
      '3+4=7로 나누면 접함을 놓쳐. r=5인데 25와 비교해도 놓쳐.',
    ),
    d(
      '【7. 다음】\n'
          '중심·r → d → d ? r → 개수 0·1·2\n'
          '다음: 교점 좌표(연립)',
      '개수는 거리로, 좌표는 원에 직선을 대입해 구해.',
    ),
  ];

  static final p45 = <String>[
    d(
      '【1. 원과 직선의 교점】\n'
          '앞: d와 r로 개수\n'
          '지금: 그 점의 좌표\n'
          '한 줄: 개수는 거리, 좌표는 연립',
      '직선을 원에 넣어 이차를 풀어. 근이 교점의 한 좌표야. 오른쪽 도형 탭은 x축과 원의 만남이야.',
      'hgeo45_axis',
    ),
    d(
      '【2. 왜 대입인가】\n'
          '원 위이면서 직선 위인 점\n'
          '한 줄: 한 문자를 없애 이차를 만든다',
      '직선은 일차이므로 y=mx+k 또는 x=상수로 정리하기 쉬워. 원에 넣으면 한 문자에 대한 이차식이야.',
    ),
    d(
      '【3. 예제】\n유형1\n'
          '원 x²+y²=25, y=0\n'
          'x=±5\n'
          '한 줄: 축이면 바로 대입',
      '① y=0을 넣으면 x²=25.\n'
          '② 교점은 (5,0), (−5,0)이야. 퀴즈에서는 x좌표만 묻거나 객관식으로 골라.',
    ),
    d(
      '【4. 역산】\n유형2\n'
          '원 x²+y²=25, 직선 y=k와 한 점에서 만날 때 |k|는?\n'
          '5\n'
          '한 줄: 접하면 |k|=r',
      '① 대입 x²+k²=25가 중근이려면 k²=25.\n'
          '② |k|=5.',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          '접점: (x−1)²+y²=4, x=3 → (3,0)\n'
          '일반: x+y=1, x²+y²=5 → x=2 또는 −1\n'
          '한 줄: 중근이면 좌표가 하나',
      '유형3 접점: 오른쪽 도형 탭은 x=3에서의 접점이야.\n'
          '유형4 y=1−x를 넣으면 (x−2)(x+1)=0. x만 구해도 돼.',
      'hgeo45_touch',
    ),
    d(
      '【6. 실수】\n'
          'x만 구하고 끝이라고 착각해 한 점만 적기\n'
          '개수 답을 좌표 자리에\n'
          '한 줄: 이 장은 좌표, 앞 장은 개수',
      'x=±5인데 (5,0)만 적으면 반쪽이야. “두 점에서 만난다”는 44단원의 답이야.',
    ),
    d(
      '【7. 다음】\n'
          '대입 → 이차 → 좌표\n'
          '다음: 원의 접선',
      '한 점에서만 만나면 그 직선이 접선이야. 식을 쓰는 법이 이어져.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // 두 원 (H-GEO-46 위치 · H-GEO-47 교점 · H-GEO-48 공통현)
  // ═══════════════════════════════════════════════════════════

  static final p46 = <String>[
    d(
      '【1. 두 원의 위치】\n'
          '중심 거리 δ를 r₁+r₂, |r₁−r₂|와 비교\n'
          '한 줄: 두 동전을 얼마나 가깝게 놓았는가',
      '이 단원은 위치만 말해. 교점 좌표는 다음이야. 오른쪽 도형 탭은 밖에서 한 점에 닿는 외접이야.',
      'hgeo46_ext',
    ),
    d(
      '【2. 왜 합과 차인가】\n'
          '외접: 반지름을 이어 붙임 δ=r₁+r₂\n'
          '내접: 큰 쪽에서 뺌 δ=|r₁−r₂|\n'
          '한 줄: 밖에서 닿으면 더하고, 안에서 닿으면 뺀다',
      '두 중심과 접점은 한 직선 위에 있어. 두 점에서 만나면 |r₁−r₂|<δ<r₁+r₂이야.',
    ),
    d(
      '【3. 예제】\n유형1\n'
          'C₁(0,0) r=3, C₂(5,0) r=2\n'
          'δ=5=3+2 → 외접\n'
          '한 줄: 합과 같으면 외접',
      '① 중심 거리 5.\n'
          '② 합 5, 차 1.\n'
          '③ δ=합이므로 외접이야. 퀴즈에서는 δ=r₁+r₂처럼 기호로 골라.',
    ),
    d(
      '【4. 역산】\n유형2\n'
          'r₁=3, r₂=2가 외접할 때 δ는?\n'
          '5\n'
          '한 줄: 외접이면 합',
      '① δ=3+2=5.\n'
          '② 내접이면 |3−2|=1이야.',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          'δ=4, r=3·2 → 두 점 (1<4<5)\n'
          'δ=1 → 내접\n'
          'δ>5 → 떨어짐\n'
          '한 줄: 등호는 접함, 사이는 두 점',
      '유형3 두 점: 오른쪽 도형 탭은 δ=4야.\n'
          '유형4 전개형이면 먼저 중심·r을 읽은 뒤 같은 비교를 해.',
      'hgeo46_two',
    ),
    d(
      '【6. 실수】\n'
          '합만 보고 차를 안 봄\n'
          '내접과 외접을 뒤집기\n'
          '한 줄: 합=외접, 차=내접',
      'δ=1, r=3과 2이면 내접이야. 등호를 “두 점”에 넣지 마.',
    ),
    d(
      '【7. 다음】\n'
          'δ를 합·차와 비교\n'
          '다음: 두 원의 교점 좌표',
      '두 식을 빼면 직선이 남고, 원에 대입하면 점이 나와.',
    ),
  ];

  static final p47 = <String>[
    d(
      '【1. 두 원의 교점】\n'
          '앞: δ로 위치\n'
          '지금: 교점의 좌표\n'
          '한 줄: 두 식을 빼면 직선, 원에 대입하면 점',
      'x²+y²가 같으면 빠져 일차식(공통현)이 남아. 오른쪽 도형 탭에서 두 원이 x=3에서 만나.',
      'hgeo47_pts',
    ),
    d(
      '【2. 왜 빼기인가】\n'
          '두 원 위의 점은 두 식을 모두 만족\n'
          '빼도 그 점은 남고, 이차 항은 사라짐\n'
          '한 줄: 이차를 지워 직선 하나를 얻는다',
      '남는 일차식을 한 원에 대입하면 이차가 되어 두 점이 나와.',
    ),
    d(
      '【3. 예제】\n유형1\n'
          'x²+y²=25, (x−6)²+y²=25\n'
          '빼면 x=3, 원에 넣어 y=±4\n'
          '한 줄: 같은 r이면 차이는 중심의 x',
      '① x²−(x−6)²=0 → 12x−36=0 → x=3.\n'
          '② 9+y²=25 → y=±4.\n'
          '③ 퀴즈에서는 x좌표만 묻거나 객관식으로 골라.',
    ),
    d(
      '【4. 역산】\n유형2\n'
          '두 교점의 x가 3일 때, 둘째 원의 중심 x는? (같은 r, 첫째 중심 0)\n'
          '6\n'
          '한 줄: 공통현은 두 중심의 중점',
      '같은 반지름이면 공통현이 두 중심의 수직이등분선이야. 중점이 3이면 다른 중심은 6이야.',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          '한 점(외접·내접): 대입하면 중근\n'
          '기울기 있는 공통현: 빼면 x+y=상수\n'
          '한 줄: 위치가 한 점이면 좌표도 하나',
      '유형3 접함: δ=r₁+r₂이면 점이 하나야.\n'
          '유형4 x²+y²=5와 (x−2)²+(y−2)²=5를 빼면 x+y−2=0.',
    ),
    d(
      '【6. 실수】\n'
          'x=3을 교점이라고 적기\n'
          '한 점만 적기\n'
          '한 줄: x=3은 공통현, 교점은 점',
      '교점은 (3,4)와 (3,−4)이야. x만 구하라는 문항이 아니면 둘 다 필요해.',
    ),
    d(
      '【7. 다음】\n'
          '빼기 → 대입 → 점\n'
          '다음: 공통현의 식만',
      '교점까지 필요 없고 두 교점을 잇는 직선만 물으면 빼기에서 멈춰.',
    ),
  ];

  static final p48 = <String>[
    d(
      '【1. 공통현】\n'
          '앞: 빼서 대입하면 교점\n'
          '지금: 빼기에서 멈춘 직선\n'
          '한 줄: 두 원 빼기 = 두 교점을 잇는 직선',
      '두 원이 서로 다른 두 점에서 만나면 그 두 점을 잇는 선분이 공통현이야. 식을 빼면 x²와 y²가 사라져 그 직선의 방정식이 바로 나와. 오른쪽 도형 탭은 x=3이야.',
      'hgeo48_vert',
    ),
    d(
      '【2. 왜 빼면 직선인가】\n'
          '교점은 두 식을 모두 만족\n'
          '빼도 그 점은 남고 이차 항은 사라짐\n'
          '한 줄: 두 원이 공유하는 점의 자취가 직선',
      '남는 일차식은 무한 직선이야. 그 직선이 공통현을 연장한 직선이야. 점의 좌표까지 필요하면 이 직선을 원에 다시 넣어.',
    ),
    d(
      '【3. 예제】\n유형1\n'
          'x²+y²=25, (x−6)²+y²=25\n'
          '빼면 x=3\n'
          '한 줄: 점이 필요 없으면 여기서 끝',
      '① (x−6)²을 전개하면 x²−12x+36+y²=25.\n'
          '② 첫 식에서 빼면 12x−36=0, x=3.\n'
          '③ 퀴즈에서는 x=3처럼 식을 고르거나, x좌표만 물어.',
    ),
    d(
      '【4. 역산】\n유형2\n'
          '같은 r, 첫째 중심 0, 공통현 x=3일 때 둘째 중심의 x는?\n'
          '6\n'
          '한 줄: 공통현은 두 중심의 수직이등분선',
      '같은 반지름이면 공통현이 두 중심을 잇는 선분의 수직이등분선이야. 중점이 3이면 다른 중심은 6이야.',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          '기울기: x²+y²=5, (x−2)²+(y−2)²=5 → x+y=2\n'
          '전개형: 계수 차이로 바로 씀\n'
          '접하면 남는 직선 = 그 점의 접선\n'
          '한 줄: 기울기가 있어도 빼기는 같다',
      '유형3 기울기: 오른쪽 도형 탭은 x+y=2야.\n'
          '유형4 전개형 x²+y²+D₁x+E₁y+F₁=0과 둘째를 빼면 (D₁−D₂)x+(E₁−E₂)y+(F₁−F₂)=0이야.',
      'hgeo48_diag',
    ),
    d(
      '【6. 실수】\n'
          '교점을 구한 뒤에야 직선을 쓰려 하기\n'
          'x=3을 교점이라고 적기\n'
          '한 줄: 이 장은 직선, 앞 장은 점',
      '①−②와 ②−①은 같은 직선이야. 두 원이 접하면 남는 직선은 접점에서의 접선과 같아져.',
    ),
    d(
      '【7. 다음】\n'
          '두 원 빼기 = 공통현\n'
          '다음: 공통접선',
      '현은 원을 가로질러. 다음 단원은 두 원을 밖에서 동시에 스치는 직선이야.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // 이동 (H-GEO-50 평행 · H-GEO-51 대칭 · H-GEO-60 종합)
  // ═══════════════════════════════════════════════════════════

  static final p50 = <String>[
    d(
      '【1. 평행이동】\n'
          '점 (x,y) → (x+p, y+q)\n'
          '식: x 자리에 x−p, y 자리에 y−q\n'
          '한 줄: 점은 더하고, 식은 뺀다',
      '모양·길이·반지름은 그대로이고 자리만 바뀌어. p>0이면 오른쪽, q>0이면 위야. 오른쪽 도형 탭은 (2,−1)을 (3,4)만큼 민 점이야.',
      'hgeo50_pt',
    ),
    d(
      '【2. 왜 식은 빼기인가】\n'
          '새 점 (x,y)는 원래 (x−p, y−q)가 온 자리\n'
          '한 줄: 식은 원점을 끌어온다',
      '점을 직접 옮길 때는 더해. 그래프의 식을 쓸 때는 빼. y=f(x)이면 y=f(x−p)+q야.',
    ),
    d(
      '【3. 예제】\n유형1\n'
          '점 (2,−1)을 (3,4)만큼 → (5,3)\n'
          '한 줄: 각 좌표에 더한다',
      '① x: 2+3=5.\n'
          '② y: −1+4=3.\n'
          '③ 퀴즈에서는 x좌표 또는 y좌표만 묻거나, 점 전체를 객관식으로 골라.',
    ),
    d(
      '【4. 역산】\n유형2\n'
          'A(−3,4)를 B(1,1)로 보낼 때 p는?\n'
          '4\n'
          '한 줄: 도착 − 출발',
      '① p=1−(−3)=4.\n'
          '② q=1−4=−3이야. 이동량은 (4,−3)이야.',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          '원 x²+y²=16을 (3,4)만큼 → (x−3)²+(y−4)²=16\n'
          '직선 y=2x+1을 위로 4 → y=2x+5\n'
          '한 줄: 원은 중심만, r은 그대로',
      '유형3 원: 오른쪽 도형 탭은 중심 (3,4), r=4야. 우변 16은 건드리지 않아.\n'
          '유형4 함수: 왼쪽 3은 p=−3이므로 y=f(x+3)이야.',
      'hgeo50_circ',
    ),
    d(
      '【6. 실수】\n'
          '식에 x+p를 넣기\n'
          'r까지 더하기\n'
          '한 줄: 괄호는 (x−p), r은 그대로',
      'x²+y²=16을 (x+3)²+(y+4)²=16으로 쓰면 중심이 (−3,−4)이야. 평행이동은 크기를 바꾸지 않아.',
    ),
    d(
      '【7. 다음】\n'
          '점 +, 식 −, r 유지\n'
          '다음: 대칭이동',
      '평행은 화살표 방향이 같아. 다음 단원은 거울처럼 뒤집어.',
    ),
  ];

  static final p51 = <String>[
    d(
      '【1. 대칭이동】\n'
          'x축 (x,−y), y축 (−x,y)\n'
          '원점 (−x,−y), y=x (y,x)\n'
          '한 줄: 축은 그 좌표만 부호, y=x는 교환',
      '평행은 밀기, 대칭은 거울이야. 모양과 크기는 그대로야. 오른쪽 도형 탭은 (3,−2)의 x축 대칭이야.',
      'hgeo51_x',
    ),
    d(
      '【2. 왜 네 가지인가】\n'
          '축 거울은 그 축과 수직인 좌표만 반대\n'
          '원점은 두 축을 이어서, y=x는 자리 바꿈\n'
          '한 줄: 무엇을 거울로 두었는지 먼저 말한다',
      'x축이면 높이만 반대, y축이면 좌우만 반대야. y=x는 부호가 아니라 교환이야.',
    ),
    d(
      '【3. 예제】\n유형1\n'
          '점 (3,−2)의 x축 대칭 → (3,2)\n'
          '한 줄: y만 반대',
      '① x=3은 그대로야.\n'
          '② y: −(−2)=2.\n'
          '③ 퀴즈에서는 바뀐 좌표만 묻거나, 점 전체를 객관식으로 골라.',
    ),
    d(
      '【4. 역산】\n유형2\n'
          'x축 대칭 결과가 (3,2)일 때 원래 y는?\n'
          '−2\n'
          '한 줄: 한 번 더 하면 돌아온다',
      '① x축 대칭을 두 번 하면 원래 점이야.\n'
          '② 결과의 y가 2이면 원래 y는 −2야.',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          'y축 (3,−2)→(−3,−2), 원점 →(−3,2), y=x →(−2,3)\n'
          '원 (x−3)²+(y−1)²=4의 x축 대칭 → (x−3)²+(y+1)²=4\n'
          '한 줄: 원은 중심만, r은 그대로',
      '유형3 네 거울: y=x를 원점과 섞지 마.\n'
          '유형4 원: 오른쪽 도형 탭은 중심 (3,−1), r=2야. 원점 중심 x²+y²=9는 네 대칭 모두 그대로야.',
      'hgeo51_circ',
    ),
    d(
      '【6. 실수】\n'
          'x축인데 x를 바꿈\n'
          'y=x를 원점 대칭으로\n'
          '한 줄: x축은 y부호, y=x는 교환',
      '(3,−2)의 y=x 대칭을 (−3,2)로 쓰면 원점 대칭이야. 반지름은 길이이므로 부호가 없어.',
    ),
    d(
      '【7. 다음】\n'
          '기준 → 부호 또는 교환 → r 유지\n'
          '다음: 이동 종합',
      '평행은 더하기, 대칭은 부호·교환이야. 둘을 이으면 순서가 답을 바꿔.',
    ),
  ];

  static final p60 = <String>[
    d(
      '【1. 이동 종합】\n'
          '평행: (p,q)로 밀기\n'
          '대칭: 기준 너머로 뒤집기\n'
          '한 줄: 밀기인가 접기인가를 먼저 말한다',
      '50단원은 밀기, 51단원은 뒤집기야. 이 단원은 둘을 한 문제에 이어서 써. 오른쪽 도형 탭은 (1,0)을 x축 대칭한 뒤 (0,2)만큼 민 점이야.',
      'hgeo60_order',
    ),
    d(
      '【2. 왜 순서가 다른가】\n'
          '먼저 대칭 후 평행 ≠ 먼저 평행 후 대칭\n'
          '한 줄: 한 단계씩 점·중심을 적는다',
      '점 (1,0)을 x축 대칭한 뒤 (0,2)만큼 밀면 (1,2)이야. 먼저 (0,2)만큼 밀면 (1,2)가 되고 x축 대칭하면 (1,−2)이야. 문제의 “다음에”를 그대로 따라.',
    ),
    d(
      '【3. 예제】\n유형1\n'
          '(1,0) → x축 대칭 → (0,2)만큼 → (1,2)\n'
          '한 줄: 중간 점을 적으면 안 틀린다',
      '① x축 대칭: (1,0)은 그대로 (1,0)이야.\n'
          '② 위로 2: (1,2).\n'
          '③ 퀴즈에서는 끝점의 x 또는 y만 물어.',
    ),
    d(
      '【4. 역산】\n유형2\n'
          '같은 두 조작을 반대로 하면 (1,0)의 y는?\n'
          '−2\n'
          '한 줄: 순서를 바꾸면 답이 바뀐다',
      '① 먼저 (0,2)만큼 밀면 (1,2).\n'
          '② x축 대칭하면 (1,−2). y는 −2야.',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          '원 (x−2)²+(y−1)²=9, y축 대칭 후 (3,−4) → 중심 (1,−3)\n'
          '직선 y=2x−1의 y축 대칭 → y=−2x−1\n'
          '한 줄: 원은 중심만 두 번 옮긴다',
      '유형3 원: 오른쪽 도형 탭은 중심 (1,−3), r=3이야. 우변 9는 그대로야.\n'
          '유형4 점 (−1,4)를 원점 대칭한 뒤 x축으로 2 → (3,−4).',
      'hgeo60_circ',
    ),
    d(
      '【6. 실수】\n'
          '순서를 바꿔 계산\n'
          'r을 이동량만큼 더하기\n'
          '한 줄: 중간 점을 적고, r은 그대로',
      '식에 x+p를 넣는 실수와, x축인데 x를 바꾸는 실수가 겹치면 더 멀어져. 중심은 원 위가 아니야.',
    ),
    d(
      '【7. 다음】\n'
          '대상 확인 → 한 단계씩 → r·부호 검산\n'
          '도형의 방정식 줄기는 여기까지',
      '밀기는 더하고, 접기는 부호·교환이야. 모양을 그대로 두고 자리만 옮기는 일을 마쳤어.',
    ),
  ];

  // ═══════════════════════════════════════════════════════════
  // 접선 길이 · 공통접선 · 현의 방정식 (H-GEO-72, 73, 74)
  // ═══════════════════════════════════════════════════════════

  static final p72 = <String>[
    d(
      '【1. 접선의 길이】\n'
          '앞: 접선의 식\n'
          '지금: 외부 점에서 접점까지 길이\n'
          'PT = √(d²−r²)\n'
          '한 줄: 식 대신 피타고라스',
      '반지름과 접선이 직각이므로, 빗변 d에서 r을 빼 제곱한 뒤 근호를 씌워. 오른쪽 도형 탭은 5-12-13이야.',
      'hgeo72_len',
    ),
    d(
      '【2. 왜 빼는가】\n'
          '∠OTP=90°, 빗변 OP=d\n'
          '한 줄: 직각은 접점에 있다',
      '원 위이면 d=r, 길이는 0이야. 원 안이면 실수 접선이 없어.',
    ),
    d(
      '【3. 예제】\n유형1\n'
          '원 x²+y²=25, 점 (0,13)\n'
          '√(169−25)=12\n'
          '한 줄: 5-12-13',
      '① d=13, r=5.\n'
          '② 169−25=144, 길이는 12.',
    ),
    d(
      '【4. 역산】\n유형2\n'
          'r=5, 접선 길이 12일 때 d는?\n'
          '13\n'
          '한 줄: d²=PT²+r²',
      '① 144+25=169.\n'
          '② d=13.',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          'x²+y²=9, (5,0) → 4\n'
          '(x−1)²+(y−2)²=4, (1,6) → 2√3\n'
          '한 줄: 길이의 제곱 = 원 식에 점을 넣은 값',
      '유형3 3-4-5: √(25−9)=4.\n'
          '유형4 비원점: d=|6−2|=4, r=2, √(16−4)=2√3.\n'
          '거듭제곱만 물으면 근호를 열지 않아도 돼.',
    ),
    d(
      '【6. 실수】\n'
          '√(d−r)로 쓰기\n'
          '13−5=8을 길이로\n'
          '한 줄: √(d²−r²), 제곱을 먼저',
      '√169−25로 쓰면 13−25가 돼. 괄호를 씌워.',
    ),
    d(
      '【7. 다음】\n'
          'd, r 확인 → √(d²−r²)\n'
          '다음: 두 원의 위치',
      '한 원의 접선 길이를 알았어. 이제 두 원이 어떻게 놓였는지 봐.',
    ),
  ];

  static final p73 = <String>[
    d(
      '【1. 공통접선】\n'
          '앞: 한 원을 스치는 접선\n'
          '지금: 두 원에 동시에 접하는 직선\n'
          '한 줄: 각 중심에서 직선까지 거리 = 각 반지름',
      '한 직선이 두 원을 모두 한 점에서만 만나. 개수는 두 원의 위치(46단원)에 따라 달라져. 오른쪽 도형 탭은 밖에서 떨어진 두 원이야.',
      'hgeo73_sep',
    ),
    d(
      '【2. 왜 외와 내인가】\n'
          '외접선: 두 원을 같은 쪽에서 스침\n'
          '내접선: 두 원 사이로 지나가며 반대쪽에서 스침\n'
          '한 줄: 같은 쪽이면 외, 사이이면 내',
      '떨어져 있으면 위·아래 외접선 두 개, 사이로 교차하는 내접선 두 개, 모두 4개야. 겹칠수록 사이로 지나갈 자리가 없어져.',
    ),
    d(
      '【3. 예제】\n유형1\n'
          'C₁(0,0) r=3, C₂(8,0) r=1\n'
          'δ=8>4 → 떨어짐 → 공통접선 4\n'
          '한 줄: 먼저 위치, 다음에 개수',
      '① 합 4, 차 2, δ=8이므로 외부에서 떨어져.\n'
          '② 개수는 4야. 식을 묻지 않으면 여기서 끝이야.',
    ),
    d(
      '【4. 역산】\n유형2\n'
          '공통접선이 3개이면 두 원의 위치는?\n'
          '외접 δ=r₁+r₂\n'
          '한 줄: 3개 = 밖에서 한 점',
      '① 떨어지면 4, 외접이면 3, 두 점이면 2, 내접이면 1, 포함이면 0이야.\n'
          '② 퀴즈에서는 개수를 쓰거나 δ=r₁+r₂처럼 골라.',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          '외접 δ=5, r=3·2 → 3개\n'
          '두 점 1<δ<합 → 2개(외접선)\n'
          '내접 → 1개, 포함 → 0개\n'
          '한 줄: 가까워질수록 공통접선이 줄어든다',
      '유형3 외접: 오른쪽 도형 탭은 δ=5야.\n'
          '유형4 식을 쓰면 각 중심에서 거리=반지름, 외접선은 부호가 같고 내접선은 반대야.',
      'hgeo73_ext',
    ),
    d(
      '【6. 실수】\n'
          '위치를 안 보고 항상 4\n'
          '내접과 외접의 개수를 뒤집기\n'
          '한 줄: 개수는 위치의 결과',
      '원점 접선 공식 y=mx±r√(1+m²)를 두 원에 따로 쓰면 같은 직선이 아닐 수 있어. 한 직선이 두 거리 조건을 동시에 만족해야 공통이야.',
    ),
    d(
      '【7. 다음】\n'
          '위치 → 개수 4·3·2·1·0\n'
          '다음: 현의 방정식',
      '접선은 원을 밖에서 스쳐. 중점이 주어지면 원 하나를 가로지르는 현의 식을 바로 쓸 수 있어.',
    ),
  ];

  static final p74 = <String>[
    d(
      '【1. 현의 방정식】\n'
          '앞: 두 원을 빼서 얻는 공통현\n'
          '지금: 한 원에서 중점이 주어진 현\n'
          '한 줄: OM ⊥ 현 → x₁x+y₁y=x₁²+y₁²',
      '원 x²+y²=r²에서 현의 중점이 (x₁,y₁)이면, 중심과 중점을 잇는 선이 현과 수직이야. 오른쪽 도형 탭은 중점 (3,0), 현 x=3이야.',
      'hgeo74_mid',
    ),
    d(
      '【2. 왜 우변이 r²가 아닌가】\n'
          '접선: 점이 원 위 → 우변 r²\n'
          '현: 중점은 원 안 → 우변 OM²\n'
          '한 줄: 우변은 중점까지 거리의 제곱',
      '원 위의 점 (x,y)가 중점 M을 지나고 OM과 수직이므로 x₁(x−x₁)+y₁(y−y₁)=0이야. 정리하면 x₁x+y₁y=x₁²+y₁²이야.',
    ),
    d(
      '【3. 예제】\n유형1\n'
          '원 x²+y²=25, 중점 (3,0)\n'
          '3x=9 → x=3\n'
          '한 줄: 중점이 x축 위면 현은 세로',
      '① OM=(3,0)이므로 현은 세로선이야.\n'
          '② 공식 3x=9, x=3. 교점은 (3,±4)이야.',
    ),
    d(
      '【4. 역산】\n유형2\n'
          '원 x²+y²=25, 현 x=3의 중점의 x좌표는?\n'
          '3\n'
          '한 줄: 원점 중심이면 중점은 수선의 발',
      '① 현 x=3에 원점에서 수선을 내리면 (3,0)이야.\n'
          '② 중점의 x가 곧 현의 x이야.',
    ),
    d(
      '【5. 예제 · 다른 유형】\n유형3\n'
          '중점 (1,2), x²+y²=13 → x+2y=5\n'
          '중점이 원 위 (3,4) → 3x+4y=25 (접선)\n'
          '한 줄: 원 위면 우변이 r²',
      '유형3 기울기: 오른쪽 도형 탭은 x+2y=5야.\n'
          '유형4 접선과의 경계: x₁²+y₁²=r²이면 현의 길이가 0이라 접선과 같아져.',
      'hgeo74_gen',
    ),
    d(
      '【6. 실수】\n'
          '우변을 항상 r²로\n'
          '중점을 접점으로 착각\n'
          '한 줄: 중점이면 OM², 접점이면 r²',
      '중점 (3,0), r=5인데 3x=25로 쓰면 원과 만나지 않아. 두 원이 없으면 빼기를 쓰지 않아.',
    ),
    d(
      '【7. 다음】\n'
          '중점 → x₁x+y₁y=x₁²+y₁²\n'
          '다음: 평행이동',
      '원 단원의 식은 여기까지야. 이제 그림을 통째로 밀거나 뒤집어.',
    ),
  ];
}
