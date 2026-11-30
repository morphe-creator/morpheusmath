import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_routes.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_scaffold.dart';

/// 비문학 훈련소 입구. 「철학 계보」와 「단계별 훈련」으로 나뉜다.
class NonfictionCornerHubScreen extends StatelessWidget {
  const NonfictionCornerHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StagedReadingScaffold(
      title: '비문학 훈련소',
      onBack: () {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(AppRoutes.classroomKorean);
        }
      },
      body: ListView(
        key: const ValueKey('nonfiction-corner-hub'),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          const Text(
            '읽고 싶은 길을 고르세요.',
            style: TextStyle(
              color: SocialStudyChrome.inkSoft,
              fontSize: 15,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          StagedReadingCard(
            key: const ValueKey('nonfiction-hub-lineage'),
            onTap: () => context.push(AppRoutes.nonfictionLineage),
            child: const _HubTile(
              title: '철학 계보',
              subtitle: '동양과 서양 철학의 흐름을 따라 읽어요.',
              icon: Icons.account_tree_outlined,
            ),
          ),
          const SizedBox(height: 12),
          StagedReadingCard(
            key: const ValueKey('nonfiction-hub-staged'),
            onTap: () => context.push(StagedReadingRoutes.root),
            child: const _HubTile(
              title: '단계별 훈련',
              subtitle: '단계에 맞춰 차근차근 독해해요.',
              icon: Icons.stairs_outlined,
            ),
          ),
        ],
      ),
    );
  }
}

class _HubTile extends StatelessWidget {
  const _HubTile({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: SocialStudyChrome.paperDeep,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: SocialStudyChrome.seal, size: 28),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: SocialStudyChrome.ink,
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  color: SocialStudyChrome.inkSoft,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right, color: SocialStudyChrome.inkSoft),
      ],
    );
  }
}
