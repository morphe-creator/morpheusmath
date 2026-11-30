import 'package:flutter/material.dart';
import 'package:morpheusmath/features/social/domain/inbox_notifications.dart';

/// 로비 도크·핫스팟 모서리에 걸치는 알림 개수 배지.
///
/// 배경은 테마 [ColorScheme.error], 글자는 [ColorScheme.onError] 를 써서
/// 모든 상태에서 대비율을 테마 쌍으로 맞춘다.
class LobbyMessageBadge extends StatelessWidget {
  const LobbyMessageBadge({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final label = InboxNotifications.badgeLabel(count);
    if (label == null) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    final wide = label.length > 1;
    return Semantics(
      label: count > 99 ? '읽지 않은 알림 99개 이상' : '읽지 않은 알림 $count개',
      child: Container(
        constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
        padding: EdgeInsets.symmetric(horizontal: wide ? 4 : 0),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: cs.error,
          borderRadius: BorderRadius.circular(9),
          boxShadow: const [
            BoxShadow(
              color: Color(0x66000000),
              blurRadius: 2,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: cs.onError,
            fontSize: 9,
            fontWeight: FontWeight.w800,
            height: 1,
          ),
        ),
      ),
    );
  }
}
