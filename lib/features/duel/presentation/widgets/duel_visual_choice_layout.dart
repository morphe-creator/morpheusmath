import 'package:flutter/material.dart';

/// 대결 객관식에 자료(도형·그래프·그림)가 있을 때의 왼쪽 칸.
///
/// 규칙: 자료는 오른쪽 칸, 보기는 발문 바로 아래.
/// 보기와 정답 확인 버튼의 높이를 먼저 잡고, 남는 높이만 발문에 준다.
/// 그래서 발문이 길어도 보기가 화면 밖으로 밀려나지 않는다.
/// (발문이 넘치면 발문만 스크롤된다.)
class DuelVisualChoiceColumn extends StatelessWidget {
  const DuelVisualChoiceColumn({
    super.key,
    required this.stem,
    required this.choices,
    this.confirm,
    this.gap = 10,
  });

  /// 발문(문장·예문·뜻). 남는 높이 안에서 스크롤된다.
  final Widget stem;

  /// 보기(+ 오답일 때 정답 안내).
  final Widget choices;

  /// 정답 확인 버튼. 칸 아래쪽에 고정한다.
  final Widget? confirm;

  final double gap;

  @override
  Widget build(BuildContext context) {
    return CustomMultiChildLayout(
      delegate: _VisualChoiceDelegate(gap: gap),
      children: [
        LayoutId(
          id: _Slot.stem,
          child: SingleChildScrollView(
            key: const Key('duel-visual-stem'),
            child: stem,
          ),
        ),
        LayoutId(
          id: _Slot.choices,
          child: SingleChildScrollView(
            key: const Key('duel-visual-choices'),
            child: choices,
          ),
        ),
        if (confirm != null)
          LayoutId(
            id: _Slot.confirm,
            // heightFactor 1: 버튼 높이만큼만 차지한다(Center는 칸 전체를 먹는다).
            child: Align(heightFactor: 1, child: confirm),
          ),
      ],
    );
  }
}

enum _Slot { stem, choices, confirm }

class _VisualChoiceDelegate extends MultiChildLayoutDelegate {
  _VisualChoiceDelegate({required this.gap});

  final double gap;

  @override
  void performLayout(Size size) {
    final width = size.width;
    var confirmH = 0.0;
    if (hasChild(_Slot.confirm)) {
      confirmH = layoutChild(
        _Slot.confirm,
        BoxConstraints(maxWidth: width, maxHeight: size.height),
      ).height;
    }
    // 보기 먼저: 발문에는 최소 한 줄(28)만 남기고, 넘치는 발문은 스크롤한다.
    final choicesMax = (size.height - confirmH - gap - 28).clamp(
      0.0,
      size.height,
    );
    final choicesH = layoutChild(
      _Slot.choices,
      BoxConstraints(minWidth: width, maxWidth: width, maxHeight: choicesMax),
    ).height;
    final stemMax = (size.height - confirmH - choicesH - gap).clamp(
      0.0,
      size.height,
    );
    final stemH = layoutChild(
      _Slot.stem,
      BoxConstraints(minWidth: width, maxWidth: width, maxHeight: stemMax),
    ).height;
    positionChild(_Slot.stem, Offset.zero);
    positionChild(_Slot.choices, Offset(0, stemH + gap));
    if (hasChild(_Slot.confirm)) {
      positionChild(_Slot.confirm, Offset(0, size.height - confirmH));
    }
  }

  @override
  bool shouldRelayout(_VisualChoiceDelegate oldDelegate) =>
      oldDelegate.gap != gap;
}
