import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/features/math_training/domain/path_finding_problem.dart';
import 'package:morpheusmath/features/math_training/domain/permutation_gap_diagram.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/neighbor_permutation_diagram.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/ordered_selection_diagram.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/path_diagram.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/permutation_gap_diagram.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/product_counting_table.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/tree_counting_diagram.dart';

/// 확률·경우의 수 개념정리 그래프 탭.
///
/// 기존 수형도·길찾기·순열 도형·곱셈표를 재사용하고,
/// 조건부 2원표·독립시행 막대만 얇게 추가한다.
class ProbabilityTheoryDiagrams {
  ProbabilityTheoryDiagrams._();

  static Widget? widgetFor(String marker) {
    final id = marker.replaceAll('__DIAGRAM:', '').replaceAll('__', '').trim();
    return switch (id) {
      'pr_tree' => const TreeCountingDiagram(
        roomy: true,
        data: TreeCountingDiagramData(
          levels: [
            ['상의A', '상의B', '상의C'],
            ['하의1', '하의2'],
          ],
        ),
      ),
      'pr_tree_coin' => const TreeCountingDiagram(
        data: TreeCountingDiagramData(
          levels: [
            ['H', 'T'],
            ['H', 'T'],
          ],
        ),
      ),
      'pr_path' => const PathDiagram(
        data: PathFindingExtras(
          layout: PathFindingLayout.abc,
          segments: [
            PathSegmentCounts(straight: 2, curve: 1),
            PathSegmentCounts(straight: 1, curve: 2),
          ],
        ),
      ),
      'pr_path_round' => const PathDiagram(
        data: PathFindingExtras(
          layout: PathFindingLayout.roundTrip,
          segments: [
            PathSegmentCounts(straight: 2, curve: 0),
            PathSegmentCounts(straight: 3, curve: 0),
            PathSegmentCounts(straight: 3, curve: 0),
            PathSegmentCounts(straight: 2, curve: 0),
          ],
        ),
      ),
      'pr_product' => const ProductCountingTable(
        data: ProductCountingTableData(
          rowTitle: '상의',
          columnTitle: '하의',
          rows: ['A', 'B', 'C'],
          columns: ['1', '2'],
        ),
      ),
      'pr_twoway' => const _TwoWayTableDiagram(),
      'pr_binomial' => const _BinomialTrialsDiagram(),
      'pe_ordered' => const OrderedSelectionDiagram(
        data: OrderedSelectionDiagramData(
          title: '5명 중 3명을 순서대로 (시상대)',
          candidates: ['A', 'B', 'C', 'D', 'E'],
          slots: ['1등', '2등', '3등'],
          visual: OrderedSelectionVisual.people,
        ),
      ),
      'pe_neighbor' => const NeighborPermutationDiagram(
        data: NeighborPermutationDiagramData(
          mode: NeighborPermutationMode.adjacentBlock,
          totalPeople: 5,
          labels: ['A', 'B'],
        ),
      ),
      'pe_gap' => PermutationGapDiagram(
        data: PermutationGapDiagramData.pair(totalPeople: 5),
      ),
      'cb_select' => const OrderedSelectionDiagram(
        data: OrderedSelectionDiagramData(
          title: '순서 없는 선택 — 같은 3명이면 한 팀',
          candidates: ['A', 'B', 'C', 'D'],
          slots: ['위원', '위원', '위원'],
          visual: OrderedSelectionVisual.people,
        ),
      ),
      _ => null,
    };
  }
}

/// 조건부확률용 2원표 (남/여 × 안경 유/무).
class _TwoWayTableDiagram extends StatelessWidget {
  const _TwoWayTableDiagram();

  @override
  Widget build(BuildContext context) {
    final accent = const Color(0xFF80DEEA);
    final cells = const [
      ['', '안경 O', '안경 X', '합'],
      ['남', '8', '4', '12'],
      ['여', '5', '3', '8'],
      ['합', '13', '7', '20'],
    ];
    return _Framed(
      title: '2원표: 전체 20명',
      accent: accent,
      child: Column(
        children: [
          for (var r = 0; r < cells.length; r++)
            Row(
              children: [
                for (var c = 0; c < cells[r].length; c++)
                  Expanded(
                    child: Container(
                      height: scaled(context, 36).clamp(30.0, 44.0),
                      alignment: Alignment.center,
                      margin: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: (r == 0 || c == 0)
                            ? Colors.white.withValues(alpha: 0.12)
                            : (r == 3 || c == 3)
                            ? accent.withValues(alpha: 0.16)
                            : Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: Text(
                        cells[r][c],
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.92),
                          fontSize: scaled(context, 13).clamp(11.0, 15.0),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          SizedBox(height: scaledSpacing(context, 8)),
          Text(
            'P(안경|남) = 8/12 = 2/3   ·   P(남|안경) = 8/13',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: accent,
              fontSize: scaled(context, 12).clamp(11.0, 14.0),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// 독립시행: 동전 3회 중 앞 2회 — 8가지 중 표시.
class _BinomialTrialsDiagram extends StatelessWidget {
  const _BinomialTrialsDiagram();

  @override
  Widget build(BuildContext context) {
    final accent = const Color(0xFFFFCC80);
    const outcomes = [
      ('HHH', false),
      ('HHT', true),
      ('HTH', true),
      ('THH', true),
      ('HTT', false),
      ('THT', false),
      ('TTH', false),
      ('TTT', false),
    ];
    return _Framed(
      title: '독립시행: 동전 3번, 앞이 정확히 2번',
      accent: accent,
      child: Column(
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final (label, hit) in outcomes)
                Container(
                  width: scaled(context, 56).clamp(48.0, 68.0),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: hit
                        ? accent.withValues(alpha: 0.28)
                        : Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: hit ? accent : Colors.white24),
                  ),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: scaled(context, 12).clamp(11.0, 14.0),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: scaledSpacing(context, 8)),
          Text(
            '전체 8가지 중 칠한 3가지 → ₃C₂ · (1/2)³ = 3/8',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: accent,
              fontSize: scaled(context, 12).clamp(11.0, 14.0),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _Framed extends StatelessWidget {
  const _Framed({
    required this.title,
    required this.accent,
    required this.child,
  });

  final String title;
  final Color accent;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: scaledSpacing(context, 8)),
      padding: EdgeInsets.all(scaledSpacing(context, 10)),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF102B2A).withValues(alpha: 0.86),
            const Color(0xFF1F2444).withValues(alpha: 0.84),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.36)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: TextStyle(
              color: accent,
              fontSize: scaled(context, 13).clamp(12.0, 15.0),
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: scaledSpacing(context, 8)),
          child,
        ],
      ),
    );
  }
}
