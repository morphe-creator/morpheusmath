/// 시뮬레이션 룸·거상 화면에서 뒤로가기를 누를 때 '잠시 나갈까요?'를 한 번 묻는다.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import 'sail/presentation/sail_dialogs.dart';
import 'sail/presentation/sail_theme.dart';

class SimLeaveScope extends StatefulWidget {
  const SimLeaveScope({
    super.key,
    required this.title,
    required this.message,
    required this.child,
  });

  final String title;
  final String message;
  final Widget child;

  static Future<void> request(BuildContext context) {
    final state = context.findAncestorStateOfType<_SimLeaveScopeState>();
    if (state != null) return state.request();
    // 뒤로 버튼이 이 스코프보다 바깥 context 를 쓰면 조상을 못 찾는다.
    // 같은 라우트에 maybePop 을 보내면 PopScope 가 받아 확인창을 띄운다.
    if (context.mounted) return Navigator.of(context).maybePop();
    return Future.value();
  }

  @override
  State<SimLeaveScope> createState() => _SimLeaveScopeState();
}

class _SimLeaveScopeState extends State<SimLeaveScope> {
  bool _allowPop = false;
  bool _dialogOpen = false;

  Future<void> request() async {
    if (_allowPop || _dialogOpen) return;
    _dialogOpen = true;
    final shouldLeave = await showSailDialog<bool>(
      context,
      builder: (dialogContext) => SailDialogFrame(
        keyName: 'sim-leave-confirm',
        title: widget.title,
        icon: Icons.logout_rounded,
        footer: Wrap(
          alignment: WrapAlignment.end,
          spacing: 8,
          runSpacing: 8,
          children: [
            SailHoloButton(
              key: const ValueKey('sim-leave-stay'),
              dense: true,
              color: SailColors.textDim,
              label: '계속하기',
              onPressed: () => Navigator.of(dialogContext).pop(false),
            ),
            SailHoloButton(
              key: const ValueKey('sim-leave-confirm'),
              dense: true,
              label: '잠시 나가기',
              onPressed: () => Navigator.of(dialogContext).pop(true),
            ),
          ],
        ),
        children: [
          Text(widget.message, style: kSailBody),
        ],
      ),
    );
    _dialogOpen = false;
    if (shouldLeave != true || !mounted) return;
    setState(() => _allowPop = true);
    // PopScope의 canPop 변경이 화면에 반영되기 전에 바로 maybePop을 호출하면
    // 이전 값(false)에 다시 막혀 확인창만 닫히고 화면을 나가지 못한다.
    // 다음 프레임에서 이동해 버튼·시스템 뒤로가기가 모두 실제로 동작하게 한다.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).maybePop();
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _allowPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(request());
      },
      child: widget.child,
    );
  }
}
