import 'graph_lab_models.dart';

enum GraphPracticeType { graphChoice, explanationChoice }

class GraphPracticeChoice {
  const GraphPracticeChoice.graph(this.params) : text = null;

  const GraphPracticeChoice.text(this.text) : params = null;

  final GraphLabParams? params;
  final String? text;

  bool get isGraph => params != null;
  bool get isText => text != null;
}

class GraphPracticeItem {
  const GraphPracticeItem({
    required this.id,
    required this.kind,
    required this.type,
    required this.before,
    required this.after,
    required this.prompt,
    required this.choices,
    required this.answerIndex,
    required this.explanation,
  });

  final String id;
  final GraphLabKind kind;
  final GraphPracticeType type;
  final GraphLabParams before;
  final GraphLabParams after;
  final String prompt;
  final List<GraphPracticeChoice> choices;
  final int answerIndex;
  final String explanation;

  GraphPracticeChoice get answer => choices[answerIndex];
}
