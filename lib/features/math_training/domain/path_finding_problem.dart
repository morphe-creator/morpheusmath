/// A→B→… 구간별 직선·곡선 경로 수 (합·곱의 법칙 길찾기)
enum PathFindingLayout {
  abc,
  abcd,
  roundTrip,
}

class PathSegmentCounts {
  const PathSegmentCounts({
    required this.straight,
    required this.curve,
  });

  final int straight;
  final int curve;

  int get total => straight + curve;
}

class PathFindingExtras {
  const PathFindingExtras({
    required this.segments,
    required this.layout,
  });

  final List<PathSegmentCounts> segments;
  final PathFindingLayout layout;

  int get abStraight => segments.isNotEmpty ? segments[0].straight : 0;
  int get abCurve => segments.isNotEmpty ? segments[0].curve : 0;
  int get bcStraight => segments.length > 1 ? segments[1].straight : 0;
  int get bcCurve => segments.length > 1 ? segments[1].curve : 0;

  List<String> get nodeLabels => switch (layout) {
        PathFindingLayout.abc => const ['A', 'B', 'C'],
        PathFindingLayout.abcd => const ['A', 'B', 'C', 'D'],
        PathFindingLayout.roundTrip => const ['A', 'B', 'C', 'B', 'A'],
      };
}

/// '직선 n·곡선 m' 패턴이 2구간 이상인 길찾기 문제만 도식화
PathFindingExtras? parsePathFindingQuestion(String question) {
  final normalized = question.replaceAll(' ', '');
  if (!normalized.contains('직선') || !normalized.contains('곡선')) {
    return null;
  }

  final segments = <PathSegmentCounts>[];
  final pattern = RegExp(r'직선(\d+)(?:가지)?[·.]?곡선(\d+)(?:가지)?');
  for (final match in pattern.allMatches(normalized)) {
    segments.add(
      PathSegmentCounts(
        straight: int.parse(match.group(1)!),
        curve: int.parse(match.group(2)!),
      ),
    );
  }

  if (segments.length < 2) return null;

  final layout = _detectPathLayout(normalized, segments.length);
  final segmentCount = switch (layout) {
    PathFindingLayout.abc => 2,
    PathFindingLayout.abcd => 3,
    PathFindingLayout.roundTrip => 4,
  };

  return PathFindingExtras(
    segments: segments.take(segmentCount).toList(),
    layout: layout,
  );
}

PathFindingLayout _detectPathLayout(String normalized, int segmentCount) {
  final isRoundTrip = segmentCount >= 4 &&
      (normalized.contains('B→A') ||
          normalized.contains('B->A') ||
          normalized.contains('C→B') ||
          normalized.contains('C->B') ||
          normalized.contains('B→C→B→A') ||
          normalized.contains('A→B→C→B→A'));
  if (isRoundTrip) return PathFindingLayout.roundTrip;

  final isAbcd = segmentCount >= 3 &&
      (normalized.contains('C→D') ||
          normalized.contains('C->D') ||
          normalized.contains('A→D'));
  if (isAbcd) return PathFindingLayout.abcd;

  return PathFindingLayout.abc;
}
