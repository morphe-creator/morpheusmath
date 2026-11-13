import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/counsel/domain/counsel_character.dart';
import 'package:morpheusmath/features/main/presentation/widgets/hub_tap_object.dart';

class SupporterLoungeScreen extends StatelessWidget {
  const SupporterLoungeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const wood = Color(0xFF3A2A16);
    return Scaffold(
      backgroundColor: const Color(0xFF2A2118),
      appBar: AppBar(
        backgroundColor: wood,
        foregroundColor: const Color(0xFFF6EED4),
        title: const Text(
          '학습 서포터 라운지',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        leading: IconButton(
          icon: const Icon(Icons.stairs_outlined),
          tooltip: '상담실',
          onPressed: () => context.go(AppRoutes.counselDesk),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          const Text(
            '4명의 서포터가 공부 마음을 나눠 맡습니다. '
            '직접 고르거나, 학습 유형 테스트로 맞는 아이를 찾아 보세요.',
            style: TextStyle(
              color: Color(0xFFE8D5B0),
              height: 1.45,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          HubTapObject(
            haptic: HubHapticKind.selection,
            borderRadius: BorderRadius.circular(14),
            onTap: () => context.go(AppRoutes.counselPsych),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFFBBF24),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                children: [
                  Icon(Icons.psychology_alt, color: Color(0xFF3A2A16)),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '나와 맞는 서포터 찾기',
                      style: TextStyle(
                        color: Color(0xFF3A2A16),
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Icon(Icons.chevron_right, color: Color(0xFF3A2A16)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          for (final who in CounselCharacter.supporters) ...[
            _SupporterCard(
              who: who,
              onTap: () => context.go(AppRoutes.counselOf(who.id)),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _SupporterCard extends StatelessWidget {
  const _SupporterCard({required this.who, required this.onTap});

  final CounselCharacter who;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return HubTapObject(
      haptic: HubHapticKind.selection,
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xCC4A3420),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: who.accent, width: 1.4),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                who.spriteAsset,
                width: 78,
                height: 96,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    who.displayName,
                    style: const TextStyle(
                      color: Color(0xFFF6EED4),
                      fontWeight: FontWeight.w900,
                      fontSize: 17,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    who.roleLine ?? '',
                    style: TextStyle(
                      color: who.accent,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    who.welcomeLine,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFFD8C4A0),
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
