import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/features/profile/data/profile_repository.dart';
import 'package:morpheusmath/features/profile/widgets/profile_composer.dart';

/// 1층 로비 프로필 배지. 저장된 캐릭터·배경·액자로만 그린다.
class LobbyProfileBadge extends ConsumerWidget {
  const LobbyProfileBadge({super.key, this.width, this.onTap});

  /// 지정하면 기존처럼 고정 크기를 쓰고, 생략하면 기기·화면 비율에 맞춰
  /// 로비의 캐릭터 배지 크기를 자동으로 조정한다.
  final double? width;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(profileRepositoryProvider);
    final characterId = repo.resolvedCharacterId;
    final badgeWidth =
        width ?? responsiveScaled(context, phone: 72, tablet: 104);
    return Semantics(
      button: onTap != null,
      label: '프로필 열기',
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: badgeWidth,
          child: AspectRatio(
            aspectRatio: ProfileComposer.aspectRatio,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x66000000),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: ProfileComposer.fromIds(
                key: ValueKey(
                  '${characterId ?? 'none'}|${repo.effectiveBackgroundId}|${repo.effectiveFrameId}',
                ),
                characterId: characterId,
                backgroundId: repo.effectiveBackgroundId,
                frameId: repo.effectiveFrameId,
                showCharacter: characterId != null,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
