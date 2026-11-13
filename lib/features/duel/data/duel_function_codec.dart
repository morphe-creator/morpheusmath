import 'package:morpheusmath/features/math_training/domain/function_problem.dart';

/// 함수 그래프 extras ↔ Firestore 맵. 점·직선은 `{x,y}` 맵 목록(중첩 배열 아님).
class DuelFunctionCodec {
  DuelFunctionCodec._();

  static Map<String, dynamic> encode(FunctionProblemExtras e) => {
    'kind': e.kind.name,
    if (e.region != null) 'region': e.region!.name,
    if (e.targetPoint != null) 'targetPoint': _point(e.targetPoint!),
    if (e.slopeNumerator != null) 'slopeNumerator': e.slopeNumerator,
    if (e.slopeDenominator != null) 'slopeDenominator': e.slopeDenominator,
    'yIntercept': e.yIntercept,
    if (e.hintPoint1 != null) 'hintPoint1': _point(e.hintPoint1!),
    if (e.hintPoint2 != null) 'hintPoint2': _point(e.hintPoint2!),
    'showGraph': e.showGraph,
    'showDeltaHints': e.showDeltaHints,
    'latticePoints': [for (final p in e.latticePoints) _point(p)],
    'showLatticeDots': e.showLatticeDots,
    if (e.graphPoint1 != null) 'graphPoint1': _point(e.graphPoint1!),
    if (e.graphPoint2 != null) 'graphPoint2': _point(e.graphPoint2!),
    if (e.workOverlayRegion != null)
      'workOverlayRegion': e.workOverlayRegion!.name,
    if (e.systemLines != null) 'systemLines': e.systemLines,
    'graphLines': [for (final l in e.graphLines) _line(l)],
    'parabolas': [for (final p in e.parabolas) _parabola(p)],
    'askXIntercept': e.askXIntercept,
    'showPointCoordinates': e.showPointCoordinates,
    if (e.xIntercept != null) 'xIntercept': e.xIntercept,
    if (e.slopeRankCriterion != null)
      'slopeRankCriterion': e.slopeRankCriterion!.name,
  };

  static FunctionProblemExtras? decode(Map<String, dynamic>? raw) {
    if (raw == null || raw.isEmpty) return null;
    final kind = _enum(raw['kind']?.toString(), FunctionQuizKind.values);
    if (kind == null) return null;
    return FunctionProblemExtras(
      kind: kind,
      region: _enum(raw['region']?.toString(), PlaneRegion.values),
      targetPoint: _pointFrom(raw['targetPoint']),
      slopeNumerator: (raw['slopeNumerator'] as num?)?.toInt(),
      slopeDenominator: (raw['slopeDenominator'] as num?)?.toInt(),
      yIntercept: (raw['yIntercept'] as num?)?.toInt() ?? 0,
      hintPoint1: _pointFrom(raw['hintPoint1']),
      hintPoint2: _pointFrom(raw['hintPoint2']),
      showGraph: raw['showGraph'] as bool? ?? true,
      showDeltaHints: raw['showDeltaHints'] as bool? ?? false,
      latticePoints: _pointsFrom(raw['latticePoints']),
      showLatticeDots: raw['showLatticeDots'] as bool? ?? false,
      graphPoint1: _pointFrom(raw['graphPoint1']),
      graphPoint2: _pointFrom(raw['graphPoint2']),
      workOverlayRegion: _enum(
        raw['workOverlayRegion']?.toString(),
        PlaneRegion.values,
      ),
      systemLines: raw['systemLines']?.toString(),
      graphLines: _linesFrom(raw['graphLines']),
      parabolas: _parabolasFrom(raw['parabolas']),
      askXIntercept: raw['askXIntercept'] as bool? ?? true,
      showPointCoordinates: raw['showPointCoordinates'] as bool? ?? false,
      xIntercept: (raw['xIntercept'] as num?)?.toInt(),
      slopeRankCriterion: _enum(
        raw['slopeRankCriterion']?.toString(),
        SlopeRankCriterion.values,
      ),
    );
  }

  static Map<String, int> _point(GridPoint p) => {'x': p.x, 'y': p.y};

  static GridPoint? _pointFrom(Object? raw) {
    if (raw is! Map) return null;
    final m = Map<String, dynamic>.from(raw);
    final x = (m['x'] as num?)?.toInt();
    final y = (m['y'] as num?)?.toInt();
    if (x == null || y == null) return null;
    return GridPoint(x, y);
  }

  static List<GridPoint> _pointsFrom(Object? raw) {
    if (raw is! List) return const [];
    final out = <GridPoint>[];
    for (final e in raw) {
      final p = _pointFrom(e);
      if (p != null) out.add(p);
    }
    return out;
  }

  static Map<String, dynamic> _line(GraphLineDescriptor l) => {
    'index': l.index,
    'slopeNumerator': l.slopeNumerator,
    'slopeDenominator': l.slopeDenominator,
    'yIntercept': l.yIntercept,
  };

  static List<GraphLineDescriptor> _linesFrom(Object? raw) {
    if (raw is! List) return const [];
    final out = <GraphLineDescriptor>[];
    for (final item in raw) {
      if (item is! Map) continue;
      final m = Map<String, dynamic>.from(item);
      final index = (m['index'] as num?)?.toInt();
      final sn = (m['slopeNumerator'] as num?)?.toInt();
      final sd = (m['slopeDenominator'] as num?)?.toInt();
      final yi = (m['yIntercept'] as num?)?.toInt();
      if (index == null || sn == null || sd == null || yi == null) continue;
      out.add(
        GraphLineDescriptor(
          index: index,
          slopeNumerator: sn,
          slopeDenominator: sd,
          yIntercept: yi,
        ),
      );
    }
    return out;
  }

  static Map<String, dynamic> _parabola(ParabolaDescriptor p) => {
    'index': p.index,
    'aNumerator': p.aNumerator,
    'aDenominator': p.aDenominator,
    'b': p.b,
    'c': p.c,
    'showVertex': p.showVertex,
  };

  static List<ParabolaDescriptor> _parabolasFrom(Object? raw) {
    if (raw is! List) return const [];
    final out = <ParabolaDescriptor>[];
    for (final item in raw) {
      if (item is! Map) continue;
      final m = Map<String, dynamic>.from(item);
      final index = (m['index'] as num?)?.toInt();
      final an = (m['aNumerator'] as num?)?.toInt();
      final ad = (m['aDenominator'] as num?)?.toInt();
      if (index == null || an == null || ad == null) continue;
      out.add(
        ParabolaDescriptor(
          index: index,
          aNumerator: an,
          aDenominator: ad,
          b: (m['b'] as num?)?.toInt() ?? 0,
          c: (m['c'] as num?)?.toInt() ?? 0,
          showVertex: m['showVertex'] == true,
        ),
      );
    }
    return out;
  }

  static T? _enum<T extends Enum>(String? name, List<T> values) {
    if (name == null) return null;
    for (final v in values) {
      if (v.name == name) return v;
    }
    return null;
  }
}
