import 'package:flutter/material.dart';
import 'package:morpheusmath/features/social/domain/inbox_notifications.dart';

/// 로비 메시지 버튼 오른쪽 위 모서리에 걸치는 알림 개수 배지.
class LobbyMessageBadge extends StatelessWidget {
  const LobbyMessageBadge({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final label = InboxNotifications.badgeLabel(count);
    if (label == null) return const SizedBox.shrink();
    final wide = label.length > 1;
    return Semantics(
      label: count > 99 ? '읽지 않은 알림 99개 이상' : '읽지 않은 알림 $count개',
      child: Container(
        constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
        padding: EdgeInsets.symmetric(horizontal: wide ? 4 : 0),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFFE53935),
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
          style: const TextStyle(
            color: Colors.white,
            fontSize: 9,
            fontWeight: FontWeight.w800,
            height: 1,
          ),
        ),
      ),
    );
  }
}
