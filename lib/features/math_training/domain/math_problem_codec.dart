import 'package:morpheusmath/features/math_training/domain/function_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

abstract final class MathProblemCodec {
  static Map<String, dynamic> toJson(MathProblem problem) => {
        'question': problem.question,
        'answer': problem.answer,
        'explanation': problem.explanation,
        if (problem.hint != null) 'hint': problem.hint,
        'intermediateSteps': problem.intermediateSteps
            .map(
              (s) => {
                'stepIndex': s.stepIndex,
                'label': s.label,
                'expectedAnswer': s.expectedAnswer,
              },
            )
            .toList(),
        'symbols': problem.symbols,
        'horizontalLayout': problem.horizontalLayout,
        if (problem.answerPrefix != null) 'answerPrefix': problem.answerPrefix,
        if (problem.functionExtras != null)
          'functionExtras': _extrasToJson(problem.functionExtras!),
      };

  static MathProblem? fromJson(Map<String, dynamic> json) {
    final question = json['question'] as String?;
    final answer = json['answer'] as String?;
    final explanation = json['explanation'] as String?;
    if (question == null || answer == null || explanation == null) {
      return null;
    }

    final stepsRaw = json['intermediateSteps'];
    final steps = <IntermediateStep>[];
    if (stepsRaw is List) {
      for (final item in stepsRaw) {
        if (item is! Map<String, dynamic>) continue;
        final stepIndex = (item['stepIndex'] as num?)?.toInt();
        final label = item['label'] as String?;
        final expectedAnswer = item['expectedAnswer'] as String?;
        if (stepIndex == null || label == null || expectedAnswer == null) {
          continue;
        }
        steps.add(
          IntermediateStep(
            stepIndex: stepIndex,
            label: label,
            expectedAnswer: expectedAnswer,
          ),
        );
      }
    }

    final symbolsRaw = json['symbols'];
    final symbols = symbolsRaw is List
        ? symbolsRaw.whereType<String>().toList()
        : const <String>[];

    FunctionProblemExtras? extras;
    final extrasRaw = json['functionExtras'];
    if (extrasRaw is Map<String, dynamic>) {
      extras = _extrasFromJson(extrasRaw);
    }

    return MathProblem(
      question: question,
      answer: answer,
      explanation: explanation,
      hint: json['hint'] as String?,
      intermediateSteps: steps,
      symbols: symbols,
      horizontalLayout: json['horizontalLayout'] as bool? ?? false,
      answerPrefix: json['answerPrefix'] as String?,
      functionExtras: extras,
    );
  }

  static Map<String, dynamic> _extrasToJson(FunctionProblemExtras extras) => {
        'kind': extras.kind.name,
        if (extras.region != null) 'region': extras.region!.name,
        if (extras.targetPoint != null)
          'targetPoint': _pointToJson(extras.targetPoint!),
        if (extras.slopeNumerator != null)
          'slopeNumerator': extras.slopeNumerator,
        if (extras.slopeDenominator != null)
          'slopeDenominator': extras.slopeDenominator,
        'yIntercept': extras.yIntercept,
        if (extras.hintPoint1 != null)
          'hintPoint1': _pointToJson(extras.hintPoint1!),
        if (extras.hintPoint2 != null)
          'hintPoint2': _pointToJson(extras.hintPoint2!),
        'showGraph': extras.showGraph,
        'showDeltaHints': extras.showDeltaHints,
        'latticePoints': extras.latticePoints.map(_pointToJson).toList(),
        'showLatticeDots': extras.showLatticeDots,
        if (extras.graphPoint1 != null)
          'graphPoint1': _pointToJson(extras.graphPoint1!),
        if (extras.graphPoint2 != null)
          'graphPoint2': _pointToJson(extras.graphPoint2!),
        if (extras.workOverlayRegion != null)
          'workOverlayRegion': extras.workOverlayRegion!.name,
        if (extras.systemLines != null) 'systemLines': extras.systemLines,
        'graphLines': extras.graphLines.map(_lineToJson).toList(),
        'askXIntercept': extras.askXIntercept,
        'showPointCoordinates': extras.showPointCoordinates,
        if (extras.xIntercept != null) 'xIntercept': extras.xIntercept,
        if (extras.slopeRankCriterion != null)
          'slopeRankCriterion': extras.slopeRankCriterion!.name,
      };

  static FunctionProblemExtras? _extrasFromJson(Map<String, dynamic> json) {
    final kindName = json['kind'] as String?;
    if (kindName == null) return null;
    final kind = FunctionQuizKind.values
        .where((e) => e.name == kindName)
        .cast<FunctionQuizKind?>()
        .firstWhere((e) => e != null, orElse: () => null);
    if (kind == null) return null;

    return FunctionProblemExtras(
      kind: kind,
      region: _parseEnum(json['region'] as String?, PlaneRegion.values),
      targetPoint: _pointFromJson(json['targetPoint']),
      slopeNumerator: (json['slopeNumerator'] as num?)?.toInt(),
      slopeDenominator: (json['slopeDenominator'] as num?)?.toInt(),
      yIntercept: (json['yIntercept'] as num?)?.toInt() ?? 0,
      hintPoint1: _pointFromJson(json['hintPoint1']),
      hintPoint2: _pointFromJson(json['hintPoint2']),
      showGraph: json['showGraph'] as bool? ?? true,
      showDeltaHints: json['showDeltaHints'] as bool? ?? false,
      latticePoints: _pointsFromJson(json['latticePoints']),
      showLatticeDots: json['showLatticeDots'] as bool? ?? false,
      graphPoint1: _pointFromJson(json['graphPoint1']),
      graphPoint2: _pointFromJson(json['graphPoint2']),
      workOverlayRegion:
          _parseEnum(json['workOverlayRegion'] as String?, PlaneRegion.values),
      systemLines: json['systemLines'] as String?,
      graphLines: _linesFromJson(json['graphLines']),
      askXIntercept: json['askXIntercept'] as bool? ?? true,
      showPointCoordinates: json['showPointCoordinates'] as bool? ?? false,
      xIntercept: (json['xIntercept'] as num?)?.toInt(),
      slopeRankCriterion: _parseEnum(
        json['slopeRankCriterion'] as String?,
        SlopeRankCriterion.values,
      ),
    );
  }

  static Map<String, int> _pointToJson(GridPoint point) => {
        'x': point.x,
        'y': point.y,
      };

  static GridPoint? _pointFromJson(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    final x = (raw['x'] as num?)?.toInt();
    final y = (raw['y'] as num?)?.toInt();
    if (x == null || y == null) return null;
    return GridPoint(x, y);
  }

  static List<GridPoint> _pointsFromJson(Object? raw) {
    if (raw is! List) return const [];
    return raw.map(_pointFromJson).whereType<GridPoint>().toList();
  }

  static Map<String, dynamic> _lineToJson(GraphLineDescriptor line) => {
        'index': line.index,
        'slopeNumerator': line.slopeNumerator,
        'slopeDenominator': line.slopeDenominator,
        'yIntercept': line.yIntercept,
      };

  static List<GraphLineDescriptor> _linesFromJson(Object? raw) {
    if (raw is! List) return const [];
    final lines = <GraphLineDescriptor>[];
    for (final item in raw) {
      if (item is! Map<String, dynamic>) continue;
      final index = (item['index'] as num?)?.toInt();
      final slopeNumerator = (item['slopeNumerator'] as num?)?.toInt();
      final slopeDenominator = (item['slopeDenominator'] as num?)?.toInt();
      final yIntercept = (item['yIntercept'] as num?)?.toInt();
      if (index == null ||
          slopeNumerator == null ||
          slopeDenominator == null ||
          yIntercept == null) {
        continue;
      }
      lines.add(
        GraphLineDescriptor(
          index: index,
          slopeNumerator: slopeNumerator,
          slopeDenominator: slopeDenominator,
          yIntercept: yIntercept,
        ),
      );
    }
    return lines;
  }

  static T? _parseEnum<T extends Enum>(String? name, List<T> values) {
    if (name == null) return null;
    for (final value in values) {
      if (value.name == name) return value;
    }
    return null;
  }
}
