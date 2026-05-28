/// H-PE-05 비이웃 순열 — 간격(사이) 배치 풀이 도형 데이터
enum PermutationGapMode { pairInLine, chairsNonAdjacent }

class PermutationGapDiagramData {
  const PermutationGapDiagramData._({
    required this.mode,
    required this.totalPeople,
    required this.chairs,
    required this.people,
    required this.constrainedLabels,
  });

  const PermutationGapDiagramData.pair({
    required int totalPeople,
    List<String> constrainedLabels = const ['A', 'B'],
  }) : this._(
          mode: PermutationGapMode.pairInLine,
          totalPeople: totalPeople,
          chairs: 0,
          people: constrainedLabels.length,
          constrainedLabels: constrainedLabels,
        );

  const PermutationGapDiagramData.chairs({
    required int chairs,
    required int people,
  }) : this._(
          mode: PermutationGapMode.chairsNonAdjacent,
          totalPeople: 0,
          chairs: chairs,
          people: people,
          constrainedLabels: const [],
        );

  final PermutationGapMode mode;
  final int totalPeople;
  final int chairs;
  final int people;
  final List<String> constrainedLabels;

  int get otherCount => totalPeople - constrainedLabels.length;

  int get gapCount => switch (mode) {
        PermutationGapMode.pairInLine => otherCount + 1,
        PermutationGapMode.chairsNonAdjacent => chairs - people + 1,
      };

  String get methodSummary => switch (mode) {
        PermutationGapMode.pairInLine =>
          '① 나머지 $otherCount명 배치 → $otherCount!\n'
          '② 간격 $gapCount곳 중 ${constrainedLabels.length}곳에 '
          '${constrainedLabels.join('·')} 배치',
        PermutationGapMode.chairsNonAdjacent =>
          '① $people명이 앉을 간격 $gapCount곳 중 $people곳 선택\n'
          '② $people명 순서 배치 → $people!',
      };
}

PermutationGapDiagramData? parsePermutationGapDiagram(String question) {
  final chairMatch =
      RegExp(r'(\d+)개의 의자에 (\d+)명이 서로 붙지').firstMatch(question);
  if (chairMatch != null) {
    return PermutationGapDiagramData.chairs(
      chairs: int.parse(chairMatch.group(1)!),
      people: int.parse(chairMatch.group(2)!),
    );
  }

  if (!question.contains('이웃하지')) return null;
  if (!question.contains('A') && !question.contains('B')) return null;

  final countMatch = RegExp(r'(\d+)명').firstMatch(question);
  if (countMatch == null) return null;

  return PermutationGapDiagramData.pair(
    totalPeople: int.parse(countMatch.group(1)!),
  );
}

bool levelUsesPermutationGapDiagram(String levelId) => levelId == 'H-PE-05';
