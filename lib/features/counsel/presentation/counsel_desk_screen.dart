import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/app_portrait_lock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/haptic_service.dart';
import 'package:morpheusmath/core/widgets/rainbow_star_icon.dart';
import 'package:morpheusmath/features/counsel/data/counsel_form_inventory.dart';
import 'package:morpheusmath/features/counsel/domain/counsel_character.dart';
import 'package:morpheusmath/features/main/presentation/widgets/hub_tap_object.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/core/services/wallet_star_gate.dart';

class CounselDeskScreen extends ConsumerWidget {
  const CounselDeskScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const wood = Color(0xFF3A2A16);
    final forms = ref.watch(counselFormInventoryProvider).count;
    return AppPortraitLock(
      child: Scaffold(
      backgroundColor: const Color(0xFF2A2118),
      appBar: AppBar(
        backgroundColor: wood,
        foregroundColor: const Color(0xFFF6EED4),
        elevation: 0,
        title: const Text(
          '상담실',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        leading: IconButton(
          icon: const Icon(Icons.meeting_room_outlined),
          tooltip: '3층 로비',
          onPressed: () => context.go(AppRoutes.lobbyFloor3),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          const Text(
            '누구와 이야기할까요?',
            style: TextStyle(
              color: Color(0xFFF6EED4),
              fontWeight: FontWeight.w900,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            '친절한 친구 은설, 냉정한 분석가 흑설, 위로해 주는 선생님 중에서 고르면 상담신청서로 편지를 받을 수 있어요.',
            style: TextStyle(
              color: Color(0xFFE8D5B0),
              height: 1.45,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          _FormWallet(
            forms: forms,
            onBuy: () => _buyForm(context, ref),
          ),
          const SizedBox(height: 18),
          for (final who in CounselCharacter.counselors) ...[
            _CounselorCard(
              who: who,
              onTap: () => context.go(AppRoutes.counselOf(who.id)),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
      ),
    );
  }

  static Future<void> _buyForm(BuildContext context, WidgetRef ref) async {
    await ref.read(hapticServiceProvider).buttonTap();
    final stars = ref.read(gamificationRepositoryProvider);
    if (stars.redStars < StarEconomy.counselFormOmniCost) {
      if (!context.mounted) return;
      final filled = await WalletStarGate.ensureEnough(
        context: context,
        ref: ref,
        kind: StarKind.red,
        needed: StarEconomy.counselFormOmniCost,
      );
      if (!filled || !context.mounted) return;
    }
    final starsReady = ref.read(gamificationRepositoryProvider);
    final ok = await ref
        .read(counselFormInventoryProvider)
        .buyOneWithOmni(starsReady);
    ref.invalidate(gamificationRepositoryProvider);
    ref.invalidate(counselFormInventoryProvider);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok ? '상담신청서를 한 장 샀어요.' : '구매에 실패했습니다.',
        ),
      ),
    );
  }
}

class _FormWallet extends StatelessWidget {
  const _FormWallet({
    required this.forms,
    required this.onBuy,
  });

  final int forms;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xCC3A2A16),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD4A574)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
        child: Row(
          children: [
            const Icon(Icons.description_outlined, color: Color(0xFFFFE082)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '상담신청서 $forms장',
                style: const TextStyle(
                  color: Color(0xFFF6EED4),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: onBuy,
              icon: const RainbowStarIcon(size: 16),
              label: Text(
                '만능별 ${StarEconomy.counselFormOmniCost} · 구매',
                style: const TextStyle(
                  color: Color(0xFFFFE082),
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CounselorCard extends StatelessWidget {
  const _CounselorCard({required this.who, required this.onTap});

  final CounselCharacter who;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return HubTapObject(
      haptic: HubHapticKind.selection,
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFFF6EED4),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFD4A574), width: 1.6),
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xFFE8E4DC),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFF8D6E4A)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Image.asset(
                      who.spriteAsset,
                      width: 72,
                      height: 90,
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                      errorBuilder: (context, error, stack) => const SizedBox(
                        width: 72,
                        height: 90,
                        child: ColoredBox(color: Color(0xFFD8D0C4)),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      who.id == CounselCharacterId.dad
                          ? '모르페스쿨 교직원증'
                          : '모르페스쿨 학생증',
                      style: const TextStyle(
                        color: Color(0xFF8D6E4A),
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      who.displayName,
                      style: const TextStyle(
                        color: Color(0xFF3A2A16),
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                      ),
                    ),
                    if (who.roleLine != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        who.roleLine!,
                        style: TextStyle(
                          color: who.accent,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      who.welcomeLine,
                      style: const TextStyle(
                        color: Color(0xFF5A3A20),
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Color(0xFF8D6E4A)),
            ],
          ),
        ),
      ),
    );
  }
}
