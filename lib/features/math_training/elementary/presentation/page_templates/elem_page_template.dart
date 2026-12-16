/// 페이지 템플릿 공통 약속: 템플릿이 받는 재료([ElemPageContext])와 만드는 함수 모양.
library;

import 'package:flutter/widgets.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';

/// 템플릿 하나가 페이지를 그릴 때 받는 재료.
///
/// [board] 와 [chat] 은 수업 화면이 상태(입력·정답 여부)와 함께 만들어 주는 공통 부품이다.
/// 템플릿은 이것을 어떻게 배치하고 무엇을 바꿔 쓰는지만 정하면 된다.
class ElemPageContext {
  const ElemPageContext({
    required this.step,
    required this.stepIndex,
    required this.beatIndex,
    required this.board,
    required this.chat,
    this.figure,
    this.aidLeft,
    this.resolved = false,
  });

  final ElemConceptStep step;
  final int stepIndex;
  final int beatIndex;

  /// 왼쪽 칠판(식·규칙·계산 줄, 그림 장면이면 그림 카드).
  final Widget Function() board;

  /// 오른쪽 호롱 대화와 입력(채팅 애니메이션 포함).
  final Widget Function() chat;

  /// 이 페이지의 그림(없으면 null).
  final ElemFigure? figure;

  /// 풀이 도움 자료(참고 칸 · 힌트 탭)가 있는 장면이면, 왼쪽 판을 받아 감싸 주는 함수. 없으면 null.
  /// 템플릿은 왼쪽 판을 [leftPane] 으로 한 번 감싸기만 하면 된다.
  final Widget Function(Widget base)? aidLeft;

  /// 이 장면의 물음이 이미 풀렸는가(맞혔거나 답이 공개됨). 물음이 없으면 false.
  /// 정답 뒤에 칠판이 바뀌는 템플릿(수학 대본 `mathScript`)이 쓴다. 다른 템플릿은 안 읽는다(2026-12-06).
  final bool resolved;

  /// 왼쪽 판 [base] 에 참고 칸 · 힌트 탭을 입힌다(자료가 없으면 [base] 그대로).
  Widget leftPane(Widget base) => aidLeft?.call(base) ?? base;

  /// 형식 전용 필드. 없으면 [fallback].
  String field(String key, [String fallback = '']) => step.fields[key] ?? fallback;
}

typedef ElemPageBuilder = Widget Function(ElemPageContext context);