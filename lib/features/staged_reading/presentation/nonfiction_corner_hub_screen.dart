import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_labels.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_scaffold.dart';

/// 고등 비문학 훈련소 입구. 철학 계보로 이어진다.
class NonfictionCornerHubScreen extends StatelessWidget {
  const NonfictionCornerHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StagedReadingScaffold(
      title: NonfictionLabels.highSchoolTraining,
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
            '철학의 흐름을 따라 읽어요.',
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
