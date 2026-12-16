// ════════════════════════════════════════════════════════════════════
//  앱 연결용 흐름 스코프 (PC 이식 2026-12-04, 고등 사회 v2 SocFlowScope 와 같은 방식)
//  공용 템플릿 화면은 데이터만 받아 그리는 정적 화면이다. 앱에서 실제로 학습할 수 있도록
//  버튼 · 보기 · 단원 지도 노드 · 뒤로 가기 · 실험실 완료 누름을 이 스코프로 올려 보낸다.
//  스코프가 없으면(박스 미리보기 · 렌더 시험) 화면은 예전과 똑같이 그려지고 누름은 무시된다.
// ════════════════════════════════════════════════════════════════════
import 'package:flutter/widgets.dart';

import 'spec.dart';

class SciFlowScope extends InheritedWidget {
  const SciFlowScope({
    super.key,
    required super.child,
    this.onBack,
    this.onAction,
    this.onOption,
    this.onOpenNode,
    this.onLabDone,
    this.wrong = const {},
    this.unlocked,
    this.onWorksheet,
  });

  /// 상단 뒤로 가기(없으면 Navigator.maybePop)
  final VoidCallback? onBack;

  /// 오른쪽 아래 버튼(ActionS) 누름
  final ValueChanged<ActionS>? onAction;

  /// 문제 보기(①~⑤) 누름 — 0 기준 위치
  final ValueChanged<int>? onOption;

  /// 단원 지도에서 노드(또는 「시작하기」) 누름 — 노드 위치
  final ValueChanged<int>? onOpenNode;

  /// 실험실 마지막 미션 뒤 「실험 완료 · Step 2 로」 누름 (모두 성공한 미션 수, 미션 수)
  final void Function(int cleared, int total)? onLabDone;

  /// 틀린 보기(빨간 테두리)
  final Set<int> wrong;

  /// 단원 지도에서 열 수 있는 마지막 노드 위치(null = done 까지)
  final int? unlocked;

  /// 단원 지도 띠의 「학습지」(Word · PDF 만들기) 누름. null 이면 버튼을 그리지 않는다.
  final VoidCallback? onWorksheet;

  static SciFlowScope? maybeOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<SciFlowScope>();

  @override
  bool updateShouldNotify(SciFlowScope old) => old.wrong != wrong || old.unlocked != unlocked || old.onAction != onAction || old.onOption != onOption;
}
