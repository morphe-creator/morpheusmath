/// 수학 대본 데이터 모델. 파서([parseMathScript])가 만들고 화면이 읽는다.
library;

import 'math_expr.dart';

enum IssueSeverity { error, warning }

/// 대본 검사 결과 한 건. [line] 은 1부터 시작하는 줄 번호(0 이면 파일 전체).
class ScriptIssue {
  const ScriptIssue(this.line, this.message, [this.severity = IssueSeverity.error]);
  final int line;
  final String message;
  final IssueSeverity severity;

  bool get isError => severity == IssueSeverity.error;

  @override
  String toString() =>
      '${isError ? '오류' : '경고'} ${line > 0 ? '$line줄: ' : ''}$message';
}

/// 그래프 선 · 점 · 표시에 쓰는 색 이름(대본에는 한글 이름으로 쓴다).
const scriptColorNames = <String, int>{
  '빨강': 0xFFE53935,
  '파랑': 0xFF1E88E5,
  '초록': 0xFF43A047,
  '주황': 0xFFFB8C00,
  '보라': 0xFF8E24AA,
  '회색': 0xFF9E9E9E,
  '검정': 0xFF263238,
};

class CurveSpec {
  const CurveSpec({
    required this.name,
    required this.source,
    required this.expr,
    this.label,
    this.dashed = false,
    this.bold = false,
    this.color,
    this.line = 0,
  });

  /// f, g, h … (조건 식에서 `f'` 처럼 부를 때 쓰는 이름)
  final String name;
  final String source;
  final Expr expr;
  final String? label;
  final bool dashed;
  final bool bold;
  final int? color;
  final int line;
}

class PointSpec {
  const PointSpec(this.x, this.y, {this.label, this.color, this.line = 0});
  final double x, y;
  final String? label;
  final int? color;
  final int line;
}

/// 세로선(x=a) 또는 가로선(y=b).
class MarkLineSpec {
  const MarkLineSpec({
    required this.vertical,
    required this.value,
    this.dashed = false,
    this.label,
    this.color,
    this.line = 0,
  });
  final bool vertical;
  final double value;
  final bool dashed;
  final String? label;
  final int? color;
  final int line;
}

/// 음영. 구간(`a~b`)이면 [lo]·[hi], 조건(`f'<0`)이면 [cond] 를 그릴 때 계산한다.
class ShadeSpec {
  const ShadeSpec({
    this.lo,
    this.hi,
    this.cond,
    this.label,
    this.color,
    this.line = 0,
  });
  final double? lo, hi;
  final ShadeCond? cond;
  final String? label;
  final int? color;
  final int line;
}

class ShadeCond {
  const ShadeCond(this.lhs, this.op, this.rhs, this.source);
  final Expr lhs, rhs;
  final String op; // < > <= >=
  final String source;

  bool holds(double x, ExprContext ctx) {
    final a = lhs.eval(x, ctx), b = rhs.eval(x, ctx);
    if (a.isNaN || b.isNaN) return false;
    return switch (op) {
      '<' => a < b,
      '>' => a > b,
      '<=' => a <= b,
      _ => a >= b,
    };
  }
}

/// 왼쪽 칠판의 한 순간 모습(대사마다 하나).
class LeftState {
  const LeftState({
    this.xMin,
    this.xMax,
    this.yMin,
    this.yMax,
    this.curves = const [],
    this.points = const [],
    this.marks = const [],
    this.shades = const [],
    this.imageId,
    this.caption,
  });

  static const empty = LeftState();

  final double? xMin, xMax, yMin, yMax;
  final List<CurveSpec> curves;
  final List<PointSpec> points;
  final List<MarkLineSpec> marks;
  final List<ShadeSpec> shades;
  final String? imageId;
  final String? caption;

  bool get hasGraph =>
      curves.isNotEmpty || points.isNotEmpty || marks.isNotEmpty || shades.isNotEmpty;
  bool get isBlank => !hasGraph && imageId == null && caption == null;

  ExprContext get context => ExprContext({for (final c in curves) c.name: c.expr});

  LeftState copyWith({
    double? xMin,
    double? xMax,
    double? yMin,
    double? yMax,
    List<CurveSpec>? curves,
    List<PointSpec>? points,
    List<MarkLineSpec>? marks,
    List<ShadeSpec>? shades,
    String? imageId,
    Object? caption = _keep,
  }) =>
      LeftState(
        xMin: xMin ?? this.xMin,
        xMax: xMax ?? this.xMax,
        yMin: yMin ?? this.yMin,
        yMax: yMax ?? this.yMax,
        curves: curves ?? this.curves,
        points: points ?? this.points,
        marks: marks ?? this.marks,
        shades: shades ?? this.shades,
        imageId: imageId ?? this.imageId,
        caption: identical(caption, _keep) ? this.caption : caption as String?,
      );
}

const Object _keep = Object();

class ChoiceSpec {
  const ChoiceSpec(this.text, {this.reaction});
  final String text;
  final String? reaction;
}

enum StepKind { horong, question, card }

class ScriptStep {
  ScriptStep({
    required this.kind,
    required this.text,
    required this.left,
    required this.line,
    this.cardId,
  });

  final StepKind kind;
  final String text;
  final int line;
  final String? cardId;

  /// 이 대사가 나올 때 왼쪽 칠판.
  LeftState left;

  final List<ChoiceSpec> choices = [];

  /// 정답 보기 번호(0부터). 선택지가 있는 질문만.
  int? answer;

  /// 정답을 맞힌 뒤 바뀌는 왼쪽 칠판(없으면 [left] 그대로).
  LeftState? afterLeft;

  bool get hasChoices => choices.isNotEmpty;
}

class ScriptPage {
  ScriptPage(this.title, this.initialLeft);
  final String title;

  /// 첫 대사 전 왼쪽 칠판.
  LeftState initialLeft;
  final List<ScriptStep> steps = [];
}

class ScriptCard {
  const ScriptCard(this.id, this.text);
  final String id;
  final String text;
}

class MathScript {
  MathScript();
  String title = '';
  final List<String> problem = [];
  final List<String> bogi = [];
  String? finalAnswer;
  final List<String> explanation = [];
  final Map<String, ScriptCard> cards = {};
  final List<ScriptPage> pages = [];
  final List<ScriptIssue> issues = [];

  int get stepCount => pages.fold(0, (a, p) => a + p.steps.length);
  int get errorCount => issues.where((e) => e.isError).length;
  int get warningCount => issues.where((e) => !e.isError).length;
  bool get ok => errorCount == 0;
}
