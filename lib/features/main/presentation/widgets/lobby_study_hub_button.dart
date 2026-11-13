import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_teacher_request_badge.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_wall_plaque_button.dart';

/// 1층 로비 설정 버튼과 같은 패 모양. 설정 왼쪽에 두며 학습 허브를 연다.
class LobbyStudyHubButton extends ConsumerWidget {
  const LobbyStudyHubButton({super.key, this.enabled = true});

  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestCount = ref.watch(lobbyTeacherRequestCountProvider);
    final plaque = LobbyWallPlaqueButton(
      tapKey: const ValueKey('lobby-study-hub-open'),
      icon: Icons.menu_book_outlined,
      label: '학습 허브',
      enabled: enabled,
      onTap: () => context.push(AppRoutes.lobbyStudyHub),
    );
    if (requestCount <= 0) return plaque;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(child: plaque),
        Positioned(
          top: -8,
          right: 0,
          child: IgnorePointer(
            child: _TeacherRequestBadge(count: requestCount),
          ),
        ),
      ],
    );
  }
}

/// 설정·메시지 버튼과 같은 빨간 모서리 숫자 배지.
class _TeacherRequestBadge extends StatelessWidget {
  const _TeacherRequestBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final label = count > 99 ? '99+' : '$count';
    final wide = label.length > 1;
    return Semantics(
      label: count > 99 ? '선생님 요청 99개 이상' : '선생님 요청 $count개',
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
