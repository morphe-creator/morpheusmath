/// 개념정리 문제(물음)의 풀이 도움 자료: 호롱이 먼저 풀어 주는 예제, 참고 자료 칸, 힌트 그림.
///
/// 원고(`docs/elementary_concepts/*.md`)에서 물음 바로 아래에 줄로 붙이면
/// [ElemStepPrompt.aid] 가 되어 개념 화면이 알아서 그려 준다.
///
/// ```
/// 물음: 두 점 A(2, 1), B(8, 9) 사이의 거리는?
/// 정답: 10
/// 예제: 예                                   ← 이 물음은 호롱이 풀어 주는 예제(학생 입력 없음)
/// 풀이단계: 먼저 가로 차를 구해요. | Δx = 8 − 2 = 6   ← 「호롱 말 | 칠판 줄」, 여러 줄
/// 참고제목: 거리 공식                          ← 참고 칸 제목(선택)
/// 참고식: AB = √{(x₂ − x₁)² + (y₂ − y₁)²} ; 가로 차와 세로 차를 먼저 구해요   ← 「 ; 」로 줄 나눔
/// 참고: plane:... | 설명                       ← 참고 그림(선택, 그림 아이디 · 캡션)
/// 힌트그림: plane:... | 설명                    ← 공간이 모자랄 때 힌트 탭에 쓸 그림(없으면 참고 그림)
/// ```
///
/// 같은 틀을 다른 단원 원고에서도 그대로 쓴다. 코드(Dart)를 고칠 필요가 없다.
library;

import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

/// 예제 풀이의 한 걸음: 호롱 말 + 칠판에 쌓이는 줄(수식 글).
class ElemWorkedStep {
  const ElemWorkedStep({required this.say, this.board = ''});

  /// 호롱이 이 걸음에서 하는 말(해요체).
  final String say;

  /// 칠판에 쌓이는 줄(예: `Δx = 8 − 2 = 6`). 비우면 칠판은 그대로.
  final String board;
}

/// 호롱이 문제를 한 걸음씩 풀어 주는 예제(개념정리 문제의 1번). 학생은 「다음 풀이」만 눌러 따라온다.
class ElemWorkedExample {
  const ElemWorkedExample({required this.steps, this.expr = ''});

  final List<ElemWorkedStep> steps;

  /// 칠판 맨 위 큰 줄(비우면 물음 글을 쓰지 않고 줄만 쌓는다).
  final String expr;
}

/// 참고 자료 한 장(공식 카드 · 그래프 · 도형). 왼쪽 판에 여유가 있으면 판 아래에 붙고,
/// 모자라면 「힌트」 탭 안에서 필기와 함께 보인다.
class ElemReference {
  const ElemReference({this.title = '참고', this.lines = const [], this.figure});

  final String title;

  /// 공식 · 설명 줄(수식 글). 각 줄이 한 칸을 차지한다.
  final List<String> lines;
  final ElemFigure? figure;
}

/// 물음 하나에 붙는 풀이 도움 자료 묶음.
class ElemSolveAid {
  const ElemSolveAid({this.worked, this.reference, this.hintFigure});

  /// 있으면 이 물음은 호롱이 풀어 주는 예제다(학생 입력·채점 없음).
  final ElemWorkedExample? worked;

  /// 참고 자료 칸.
  final ElemReference? reference;

  /// 힌트 탭 전용 그림. 없으면 [reference] 의 그림을 쓴다.
  final ElemFigure? hintFigure;

  /// 참고 칸이나 힌트 탭으로 보여 줄 내용이 있는지.
  bool get hasPanel => reference != null || hintFigure != null;

  /// 힌트 탭 그림(힌트 그림 → 참고 그림 순).
  ElemFigure? get tabFigure => hintFigure ?? reference?.figure;

  bool get isWorked => worked != null;
}

/// 참고 칸 배치 기준. 폰과 태블릿은 따로 정한다(태블릿 = 짧은 변 600dp 이상).
class ElemAidLayoutSpec {
  const ElemAidLayoutSpec({
    required this.tablet,
    required this.minPanel,
    required this.maxPanel,
    required this.hysteresis,
    required this.gap,
    required this.tabBar,
  });

  final bool tablet;

  /// 이보다 남는 세로 공간이 작으면 참고 칸을 붙이지 않고 힌트 탭으로 넘긴다.
  final double minPanel;

  /// 참고 칸 세로 상한.
  final double maxPanel;

  /// 힌트 탭 → 참고 칸으로 돌아갈 때 더 필요한 여유(깜빡임 방지).
  final double hysteresis;
  final double gap;
  final double tabBar;

  static const double tabletShortSide = 600;

  static const phone = ElemAidLayoutSpec(tablet: false, minPanel: 170, maxPanel: 210, hysteresis: 24, gap: 6, tabBar: 38);
  static const tabletSpec = ElemAidLayoutSpec(tablet: true, minPanel: 190, maxPanel: 300, hysteresis: 30, gap: 10, tabBar: 44);

  static ElemAidLayoutSpec forShortSide(double shortSide) => shortSide >= tabletShortSide ? tabletSpec : phone;

  /// 남는 공간 [spare]에 따라 참고 칸을 붙일지. [wasInline] 이면 [minPanel], 아니면 여유를 더 둔다.
  bool fitsInline(double spare, {required bool wasInline}) => spare >= (wasInline ? minPanel : minPanel + hysteresis);

  double panelHeight(double spare) => spare.clamp(minPanel, maxPanel).toDouble();
}
