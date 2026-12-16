/// 별이 모자라 학습이 멈춘 화면에 두는 공용 「충전 · 교환」 버튼.
///
/// 누르면 [showStarShortageSheet] (만능별 교환 · 광고 · 상점)가 뜨고,
/// 잔액이 채워지면 [onResolved] 로 원래 동작(입장 요금 다시 내기 등)을 이어 간다.
/// ProviderScope 가 없는 곳(옛 시험)에서는 아무것도 그리지 않는다.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';
import 'package:morpheusmath/core/widgets/star_shortage_sheet.dart';

class StarRechargeEntryButton extends StatelessWidget {
  const StarRechargeEntryButton({
    super.key,
    required this.kind,
    required this.needed,
    this.onResolved,
    this.color = const Color(0xFF2563EB),
    this.label,
  });

  final StarKind kind;
  final int needed;
  final Future<void> Function()? onResolved;
  final Color color;
  final String? label;

  static bool _hasScope(BuildContext context) {
    try {
      ProviderScope.containerOf(context, listen: false);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasScope(context)) return const SizedBox.shrink();
    return Consumer(
      builder: (context, ref, _) => FilledButton.icon(
        key: const ValueKey('star-recharge-entry'),
        onPressed: () => showStarShortageSheet(
          context: context,
          ref: ref,
          kind: kind,
          needed: needed,
          onResolved: onResolved,
        ),
        style: FilledButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        ),
        icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
        label: Text(label ?? '${kind.labelKo} 충전 · 교환하기'),
      ),
    );
  }
}

/// WidgetRef 없이(StatefulWidget 화면 등) 공용 충전 · 교환 창을 띄운다. 채워지면 true.
Future<bool> showStarRechargeSheet(
  BuildContext context, {
  required StarKind kind,
  required int needed,
}) async {
  if (!StarRechargeEntryButton._hasScope(context)) return false;
  final resolved = await showCosmicDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => StarShortageSheet(kind: kind, needed: needed),
  );
  return resolved == true;
}
