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

/// 길찾기 문제 문장에서 구간 수를 읽어 도식용 데이터를 만든다.
///
/// 지원 형식:
/// 1) `직선 n·곡선 m` (2구간 이상) — 그림에 직선/곡선 구분
/// 2) `A→B n가지, B→C m가지` … — 총 가지만 있을 때 평행 직선으로 표시
PathFindingExtras? parsePathFindingQuestion(String question) {
  final normalized = question.replaceAll(' ', '');

  // 1) 직선·곡선 명시
  final curveSegs = <PathSegmentCounts>[];
  final curvePattern = RegExp(r'직선(\d+)(?:가지)?[·.]?곡선(\d+)(?:가지)?');
  for (final match in curvePattern.allMatches(normalized)) {
    curveSegs.add(
      PathSegmentCounts(
        straight: int.parse(match.group(1)!),
        curve: int.parse(match.group(2)!),
      ),
    );
  }
  if (curveSegs.length >= 2) {
    final layout = _detectPathLayout(normalized, curveSegs.length);
    final segmentCount = _segmentCountFor(layout);
    return PathFindingExtras(
      segments: curveSegs.take(segmentCount).toList(),
      layout: layout,
    );
  }

  // 2) A→B n가지 (총 가지만)
  final simpleSegs = <PathSegmentCounts>[];
  final simplePattern = RegExp(r'[A-Z]→[A-Z](\d+)가지');
  for (final match in simplePattern.allMatches(normalized)) {
    final n = int.parse(match.group(1)!);
    // 총 n을 직선 n으로 (그림용)
    simpleSegs.add(PathSegmentCounts(straight: n, curve: 0));
  }
  // "A에서 B까지 … n가지" 서술형 (2구간 이상 연속 서술)
  if (simpleSegs.length < 2) {
    final narr = RegExp(
      r'(?:A에서\s*B|A→B)[^\d]*(\d+)가지[^\d]*(?:B에서\s*C|B→C)[^\d]*(\d+)가지',
    ).firstMatch(question.replaceAll('\n', ' '));
    if (narr != null) {
      simpleSegs
        ..clear()
        ..add(PathSegmentCounts(
          straight: int.parse(narr.group(1)!),
          curve: 0,
        ))
        ..add(PathSegmentCounts(
          straight: int.parse(narr.group(2)!),
          curve: 0,
        ));
    }
  }

  if (simpleSegs.length < 2) return null;

  final layout = _detectPathLayout(normalized, simpleSegs.length);
  final segmentCount = _segmentCountFor(layout);
  return PathFindingExtras(
    segments: simpleSegs.take(segmentCount).toList(),
    layout: layout,
  );
}

int _segmentCountFor(PathFindingLayout layout) => switch (layout) {
      PathFindingLayout.abc => 2,
      PathFindingLayout.abcd => 3,
      PathFindingLayout.roundTrip => 4,
    };

PathFindingLayout _detectPathLayout(String normalized, int segmentCount) {
  final isRoundTrip = segmentCount >= 4 &&
      (normalized.contains('B→A') ||
          normalized.contains('B->A') ||
          normalized.contains('C→B') ||
          normalized.contains('C->B') ||
          normalized.contains('B→C→B→A') ||
          normalized.contains('A→B→C→B→A') ||
          normalized.contains('왕복'));
  if (isRoundTrip) return PathFindingLayout.roundTrip;

  final isAbcd = segmentCount >= 3 &&
      (normalized.contains('C→D') ||
          normalized.contains('C->D') ||
          normalized.contains('A→D'));
  if (isAbcd) return PathFindingLayout.abcd;

  return PathFindingLayout.abc;
}
