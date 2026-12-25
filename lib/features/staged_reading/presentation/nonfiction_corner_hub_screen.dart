import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_labels.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_models.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_routes.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_track.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_scaffold.dart';

/// 고등 비문학 훈련소 입구. 철학 계보와 분야별 실전 장문(8~10단계)으로 이어진다.
class NonfictionCornerHubScreen extends StatelessWidget {
  const NonfictionCornerHubScreen({super.key});

  static const _highFields = <(StagedReadingField, IconData, String)>[
    (
      StagedReadingField.science,
      Icons.science_outlined,
      '8~10단계 실전 과학 장문',
    ),
    (
      StagedReadingField.socialScience,
      Icons.account_balance_outlined,
      '8~10단계 실전 사회과학 장문',
    ),
    (
      StagedReadingField.arts,
      Icons.palette_outlined,
      '8~10단계 실전 예술 장문',
    ),
    (
      StagedReadingField.people,
      Icons.person_search_outlined,
      '8~10단계 실전 인물 장문',
    ),
    (
      StagedReadingField.technology,
      Icons.precision_manufacturing_outlined,
      '8~10단계 실전 기술 장문',
    ),
  ];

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
            '철학 계보와 분야별 실전 장문(8~10단계)을 골라 읽어요.',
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
          const SizedBox(height: 22),
          const Text(
            '분야별 실전 장문 (8~10단계)',
            style: TextStyle(
              color: SocialStudyChrome.seal,
              fontWeight: FontWeight.w900,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final twoCol = constraints.maxWidth >= 680;
              final tiles = [
                for (final (field, icon, desc) in _highFields)
                  _buildFieldCard(context, field, icon, desc),
              ];
              if (!twoCol) {
                return Column(
                  children: [
                    for (final tile in tiles) ...[
                      tile,
                      const SizedBox(height: 12),
                    ],
                  ],
                );
              }
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final tile in tiles)
                    SizedBox(
                      width: (constraints.maxWidth - 12) / 2,
                      child: tile,
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFieldCard(
    BuildContext context,
    StagedReadingField field,
    IconData icon,
    String desc,
  ) {
    final count = StagedReadingCatalog.unitsFor(field: field.id)
        .where((u) => StagedReadingTrack.high.containsStage(u.stage))
        .length;
    return StagedReadingCard(
      key: ValueKey('nonfiction-hub-high-${field.id}'),
      onTap: () => context.push(
        StagedReadingRoutes.fieldOf(
          field.id,
          track: StagedReadingTrack.high,
        ),
      ),
      child: _HubTile(
        title: field.labelKo,
        subtitle: '$desc · $count편',
        icon: icon,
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
