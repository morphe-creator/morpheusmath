import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/features/profile/data/profile_repository.dart';
import 'package:morpheusmath/features/profile/data/user_profile_role_repository.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_button_style.dart';
import 'package:morpheusmath/features/profile/widgets/profile_composer.dart';

/// 호롱이를 가리지 않는 왼쪽 위 프로필 자리.
///
/// 가로가 넉넉하면 호롱이 왼쪽에 두고, 4:3처럼 왼쪽 공간이 없으면 호롱이 위에 둔다.
Rect lobbyProfileChipSlot({
  required Size viewport,
  required Rect horong,
  EdgeInsets padding = EdgeInsets.zero,
  double gap = 6,
  double preferredCircle = 64,
  double minCircle = 36,
  double chipHeight = 18,
  double stackGap = 4,
}) {
  final top = math.max(4.0, math.min(8.0, padding.top));
  const left = 6.0;
  final maxLeftWidth = horong.left - gap - left;

  if (maxLeftWidth >= minCircle) {
    final circle = math.min(preferredCircle, maxLeftWidth);
    return Rect.fromLTWH(left, top, circle, circle + stackGap + chipHeight);
  }

  final maxAbove = horong.top - gap - top;
  final availW = math.max(minCircle, viewport.width * 0.18);
  var circle = math.min(
    preferredCircle,
    math.min(availW, maxAbove - stackGap - chipHeight),
  );
  if (circle < minCircle) {
    // 높이만으로 안 되면 최소 크기를 호롱이 위에 맞춘다(잘려도 겹치지는 않게).
    final fitH = math.max(minCircle, math.min(minCircle, maxAbove));
    circle = math.max(24, math.min(minCircle, fitH));
    final height = math.min(
      circle + stackGap + chipHeight,
      math.max(circle, maxAbove),
    );
    return Rect.fromLTWH(left, top, circle, height);
  }
  return Rect.fromLTWH(left, top, circle, circle + stackGap + chipHeight);
}

/// 원형 사진 + '프로필' 칩. 크기는 부모가 준 자리에 맞춘다.
class LobbyProfileChip extends ConsumerWidget {
  const LobbyProfileChip({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(profileRepositoryProvider);
    final characterId = repo.resolvedCharacterId;
    final roleBadge = ref.watch(userProfileRoleRepositoryProvider).displayBadgeKo();
    return LayoutBuilder(
      builder: (context, box) {
        final chipH = math.min(20.0, math.max(14.0, box.maxHeight * 0.24));
        final gap = box.maxHeight > 40 ? 4.0 : 2.0;
        final circle = math.max(
          24.0,
          math.min(box.maxWidth, box.maxHeight - chipH - gap),
        );
        return Semantics(
          button: onTap != null,
          label: '프로필 열기',
          child: GestureDetector(
            onTap: onTap,
            child: SizedBox(
              key: const ValueKey('lobby-profile-chip'),
              width: box.maxWidth,
              height: box.maxHeight,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: circle,
                    height: circle,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x66000000),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                        border: Border.all(
                          color: LobbyChromeStyle.border,
                          width: 2,
                        ),
                      ),
                      child: ClipOval(
                        child: OverflowBox(
                          alignment: Alignment.topCenter,
                          maxHeight: circle * (3 / 2),
                          child: SizedBox(
                            width: circle,
                            height: circle * (3 / 2),
                            child: ProfileComposer.fromIds(
                              key: ValueKey(
                                '${characterId ?? 'none'}|${repo.effectiveBackgroundId}|${repo.effectiveFrameId}',
                              ),
                              characterId: characterId,
                              backgroundId: repo.effectiveBackgroundId,
                              frameId: repo.effectiveFrameId,
                              showCharacter: characterId != null,
                              borderRadius: BorderRadius.zero,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: gap),
                  LobbyChromeBox(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    child: Text(
                      roleBadge,
                      maxLines: 1,
                      style: LobbyChromeStyle.labelStyle.copyWith(
                        fontSize: math.min(11, chipH - 3),
                        height: 1.1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
